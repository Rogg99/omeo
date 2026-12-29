import "server-only";

import { randomUUID } from "node:crypto";

import { audit, matches, paginate, problem, run } from "@/server/mock/runtime";
import { store } from "@/server/mock/state";

import type { AnnotationRepository, AnnotatorDetail, AnnotatorRow, PayrollRow } from ".";

const ROW_KEYS = [
  "id",
  "name",
  "email",
  "country",
  "status",
  "tier",
  "score_percent",
  "trend_points",
  "judged_count",
  "week_reviews",
  "week_correct",
  "week_earned_cents",
  "is_validator",
  "suspended_reason",
  "since",
] as const satisfies readonly (keyof AnnotatorRow)[];

function row(a: AnnotatorDetail): AnnotatorRow {
  return Object.fromEntries(ROW_KEYS.map((k) => [k, a[k]])) as AnnotatorRow;
}

const findAnnotator = (id: string) => store().annotators.find((a) => a.id === id);
const findStatement = (id: string) => store().payroll.find((s) => s.id === id);
const WEEKLY_CAP_CENTS = 5000;

function mondayOf(day: string): string {
  const date = new Date(`${day}T00:00:00Z`);
  date.setUTCDate(date.getUTCDate() - ((date.getUTCDay() + 6) % 7));
  return date.toISOString().slice(0, 10);
}

export const annotationMock: AnnotationRepository = {
  list: (query, ctx) =>
    run(ctx, { permission: "annotation.view" }, () => {
      const rows = store()
        .annotators.filter((a) => matches(query.q, a.email, a.name))
        .filter((a) => !query.country || a.country === query.country.toUpperCase())
        .filter((a) => !query.tier || a.tier === query.tier)
        .filter((a) => !query.status || a.status === query.status)
        .map(row);
      const sorted =
        query.ordering === "volume"
          ? rows.sort((a, b) => b.judged_count - a.judged_count)
          : query.ordering === "recent"
            ? rows.sort((a, b) => b.since.localeCompare(a.since))
            : rows.sort((a, b) => (b.score_percent ?? -1) - (a.score_percent ?? -1));
      return paginate(sorted, query);
    }),

  get: (id, ctx) => run(ctx, { permission: "annotation.view" }, () => findAnnotator(id) ?? problem(404, "not_found")),

  setStatus: (id, input, ctx) =>
    run(ctx, { permission: "annotation.manage" }, ({ staff }) => {
      const a = findAnnotator(id);
      if (!a) return problem(404, "not_found");
      const before = { status: a.status, tier: a.tier, is_validator: a.is_validator };
      switch (input.action) {
        case "retrain":
          if (a.status === "suspended") return problem(409, "annotator_suspended");
          a.tier = "retrain";
          break;
        case "suspend":
          a.status = "suspended";
          a.tier = "suspended";
          a.suspended_reason = "team";
          break;
        case "reactivate":
          if (a.status !== "suspended") return problem(409, "annotator_active");
          a.status = "active";
          a.tier = "retrain";
          a.suspended_reason = null;
          break;
        case "grant_validator":
        case "revoke_validator":
          a.is_validator = input.action === "grant_validator";
          break;
      }
      const after = { status: a.status, tier: a.tier, is_validator: a.is_validator, action: input.action };
      audit(staff, "annotation.status", { type: "annotator", id }, before, { ...after, reason: input.reason });
      a.events.unshift({
        action: "annotation.status",
        after,
        reason: input.reason,
        created_at: new Date().toISOString(),
      });
      return a;
    }),

  adjust: (id, input, ctx) =>
    run(ctx, { permission: "annotation.payroll_manage" }, ({ staff }) => {
      const a = findAnnotator(id);
      if (!a) return problem(404, "not_found");
      if (input.cents === 0 || Math.abs(input.cents) > WEEKLY_CAP_CENTS) {
        return problem(400, "validation_error", {
          errors: { cents: [{ code: "invalid", message: "invalid amount" }] },
        });
      }
      a.adjustments.unshift({ ...input, applied: false, created_at: new Date().toISOString() });
      audit(staff, "annotation.adjustment", { type: "annotator", id }, null, {
        cents: input.cents,
        reason: input.reason,
      });
      return a;
    }),

  payroll: (query, ctx) =>
    run(ctx, { permission: "annotation.payroll_view" }, () => {
      const week = query.week ? mondayOf(query.week) : "2026-12-21";
      const all = store().payroll.filter((s) => s.week_start === week);
      const counts: Record<string, number> = {};
      for (const s of all) counts[s.status] = (counts[s.status] ?? 0) + 1;
      const sum = (status: string) => all.filter((s) => s.status === status).reduce((n, s) => n + s.total_cents, 0);
      const end = new Date(Date.parse(`${week}T00:00:00Z`) + 6 * 86_400_000).toISOString().slice(0, 10);
      const filtered = all.filter((s) => !query.status || s.status === query.status);
      return {
        ...paginate(filtered, query),
        summary: {
          week_start: week,
          week_end: end,
          to_pay_cents: sum("to_pay"),
          paid_cents: sum("paid"),
          counts,
          report_sent_at: all.length ? `${end}T07:00:00Z` : null,
        },
      };
    }),

  createProofUpload: (input, ctx) =>
    run(ctx, { permission: "annotation.payroll_manage" }, () => {
      const id = randomUUID();
      store().proofUploads.add(id);
      return {
        id,
        upload_url: `https://mock-storage.invalid/proofs/${id}?size=${input.size}`,
        method: "PUT" as const,
        headers: { "Content-Type": input.content_type },
        expires_at: new Date(Date.now() + 15 * 60_000).toISOString(),
      };
    }),

  markPaid: (id, input, ctx) =>
    run(ctx, { permission: "annotation.payroll_manage", stepUp: true }, ({ staff }) => {
      const s = findStatement(id);
      if (!s) return problem(404, "not_found");
      if (!store().proofUploads.delete(input.upload_id)) {
        return problem(400, "validation_error", { errors: { upload_id: [{ code: "not_found", message: "unknown" }] } });
      }
      if (s.status !== "to_pay") return problem(409, "statement_not_payable");
      if (store().payroll.some((o) => o.payment?.reference === input.reference)) {
        return problem(409, "payment_reference_used");
      }
      s.status = "paid";
      s.payment = { ...input, recorded_at: new Date().toISOString(), recorded_by: staff.name ?? staff.email };
      audit(staff, "annotation.payroll.mark_paid", { type: "payroll_statement", id }, null, {
        reference: input.reference,
        paid_on: input.paid_on,
        cents: s.total_cents,
      });
      return s;
    }),

  cancelPaid: (id, reason, ctx) =>
    run(ctx, { permission: "annotation.payroll_manage", stepUp: true }, ({ staff }) => {
      const s = findStatement(id);
      if (!s) return problem(404, "not_found");
      if (s.status !== "paid" || !s.payment) return problem(409, "statement_not_paid");
      audit(
        staff,
        "annotation.payroll.cancel_paid",
        { type: "payroll_statement", id },
        { reference: s.payment.reference },
        { reason },
      );
      s.status = "to_pay";
      s.payment = null;
      s.cancelled_payments += 1;
      return s;
    }),

  proof: (id, ctx) =>
    run(ctx, { permission: "annotation.payroll_manage" }, ({ staff }) => {
      const s: PayrollRow | undefined = findStatement(id);
      if (!s || (!s.payment && s.cancelled_payments === 0)) return problem(404, "not_found");
      audit(staff, "annotation.payroll.view_proof", { type: "payroll_statement", id }, null, null);
      return { url: "/demo/alloco.jpg", expires_in: 120 };
    }),

  resendReport: (week, ctx) =>
    run(ctx, { permission: "annotation.payroll_manage" }, ({ staff }) => {
      audit(staff, "annotation.payroll.resend_report", { type: "payroll_report", id: mondayOf(week) }, null, {
        sent: true,
      });
      return { sent: true };
    }),
};

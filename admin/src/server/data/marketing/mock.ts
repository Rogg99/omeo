import "server-only";

import { audit, paginate, problem, run } from "@/server/mock/runtime";

import type {
  AdCampaign,
  MarketingDecision,
  MarketingPublication,
  MarketingFreeze,
  MarketingMoment,
  MarketingRepository,
  Partner,
} from ".";

/** État simulé propre au marketing (données de démonstration, remises à zéro au redémarrage). */
const now = () => new Date().toISOString();
const id = (n: number) => `0194f7a0-0000-7000-8000-${String(n).padStart(12, "0")}`;

const state: {
  decisions: MarketingDecision[];
  moments: MarketingMoment[];
  freezes: MarketingFreeze[];
  partners: Partner[];
} = {
  decisions: [
    {
      id: id(1),
      level: "critical",
      decider: "operator",
      action: "new_template",
      target_type: "template",
      target_id: id(101),
      detail: { code: "post-dish-truth", series: "ce_que_contient_ton_plat" },
      outcome: "pending",
      created_at: now(),
      resolved_at: null,
    },
    {
      id: id(2),
      level: "simple",
      decider: "rule",
      action: "retention_offer",
      target_type: "retention_case",
      target_id: id(102),
      detail: { percent: 50, months: 3 },
      outcome: "done",
      created_at: now(),
      resolved_at: now(),
    },
  ],
  moments: [
    {
      id: id(11),
      code: "ramadan",
      kind: "religious",
      title: { fr: "Ramadan", en: "Ramadan" },
      message: { fr: "Ramadan ! Un défi spécial t'attend.", en: "Ramadan! A special challenge awaits." },
      countries: [],
      starts_on: "2027-02-08",
      ends_on: "2027-03-09",
      is_lunar: true,
      religious: true,
      weight: 90,
      deeplink: "",
      promo_code: null,
      poster_url: null,
      audience: "all",
      status: "planned",
      steps_done: [],
    },
    {
      id: id(12),
      code: "cm_national_day",
      kind: "national",
      title: { fr: "Fête nationale", en: "National Day" },
      message: { fr: "Bonne fête nationale !", en: "Happy National Day!" },
      countries: ["CM"],
      starts_on: "2027-05-20",
      ends_on: "2027-05-20",
      is_lunar: false,
      religious: false,
      weight: 70,
      deeplink: "",
      promo_code: null,
      poster_url: null,
      audience: "all",
      status: "planned",
      steps_done: [],
    },
  ],
  freezes: [],
  partners: [
    {
      id: id(21),
      name: "Gym Akwa Douala",
      kind: "gym",
      country: "CM",
      city: "Douala",
      website: "https://gym.example",
      contact_email: "contact@gym.example",
      audience_size: 800,
      notes: "",
      score: 85,
      stage: "contacted",
      reward: "",
      promo_code: null,
      last_contact_at: now(),
      next_followup_at: now(),
      followups: 0,
    },
  ],
};

export const marketingMock: MarketingRepository = {
  overview: (ctx) =>
    run(ctx, { permission: "marketing.view" }, () => ({
      funnel: { signups: 1240, first_scan: 930, subscribers: 112 },
      sources: [
        { source: "referral", n: 410 },
        { source: "tiktok", n: 260 },
        { source: "partner", n: 95 },
      ],
      touches_30d: { push: 3800 },
      at_risk: 64,
      pending_decisions: state.decisions.filter((d) => d.outcome === "pending").length,
      retention: { offered: 41, accepted: 17 },
      frozen_countries: state.freezes.filter((f) => !f.lifted_at).map((f) => f.country),
    })),

  decisions: (query, ctx) =>
    run(ctx, { permission: "marketing.view" }, () =>
      paginate(
        state.decisions.filter(
          (d) => (!query.outcome || d.outcome === query.outcome) && (!query.level || d.level === query.level),
        ),
        query,
      ),
    ),

  resolveDecision: (decisionId, decision, ctx) =>
    run(ctx, { permission: "marketing.manage" }, ({ staff }) => {
      const row = state.decisions.find((d) => d.id === decisionId);
      if (!row) return problem(404, "not_found");
      if (row.outcome !== "pending") return problem(400, "already_resolved");
      row.outcome = decision === "approve" ? "approved" : "refused";
      row.resolved_at = now();
      audit(staff, `marketing.decision.${decision}`, { type: "decision", id: decisionId }, null, {
        action: row.action,
      });
      return row;
    }),

  moments: (year, ctx) =>
    run(ctx, { permission: "marketing.view" }, () => ({
      items: state.moments.filter((m) => m.starts_on.startsWith(String(year))),
    })),

  seedMoments: (_year, ctx) => run(ctx, { permission: "marketing.manage" }, () => ({ created: 0 })),

  updateMoment: (momentId, patch, ctx) =>
    run(ctx, { permission: "marketing.manage" }, ({ staff }) => {
      const moment = state.moments.find((m) => m.id === momentId);
      if (!moment) return problem(404, "not_found");
      const { poster_upload_id: poster, ...rest } = patch;
      Object.assign(moment, rest);
      if (poster !== undefined) moment.poster_url = poster ? "/mock/poster.jpg" : null;
      if (patch.starts_on) moment.is_lunar = false;
      audit(staff, "marketing.moment.update", { type: "moment", id: momentId }, null, { ...patch });
      return moment;
    }),

  freezes: (ctx) => run(ctx, { permission: "marketing.view" }, () => ({ items: state.freezes })),

  freeze: (input, ctx) =>
    run(ctx, { permission: "marketing.manage" }, ({ staff }) => {
      if (!state.freezes.some((f) => f.country === input.country && !f.lifted_at)) {
        state.freezes.unshift({ country: input.country, reason: input.reason, created_at: now(), lifted_at: null });
      }
      audit(staff, "marketing.freeze", { type: "country", id: input.country }, null, { ...input });
      return null;
    }),

  liftFreeze: (country, ctx) =>
    run(ctx, { permission: "marketing.manage" }, ({ staff }) => {
      const active = state.freezes.find((f) => f.country === country && !f.lifted_at);
      if (!active) return problem(404, "not_found");
      active.lifted_at = now();
      audit(staff, "marketing.freeze.lift", { type: "country", id: country }, null, null);
      return null;
    }),

  assets: (query, ctx) => run(ctx, { permission: "marketing.view" }, () => paginate([], query)),
  publications: (query, ctx) => run(ctx, { permission: "marketing.view" }, () => paginate([], query)),

  partners: (query, ctx) =>
    run(ctx, { permission: "marketing.view" }, () =>
      paginate(
        state.partners
          .filter((p) => (!query.stage || p.stage === query.stage) && (!query.kind || p.kind === query.kind))
          .filter((p) => !query.country || p.country === query.country),
        query,
      ),
    ),

  createPartner: (input, ctx) =>
    run(ctx, { permission: "marketing.manage" }, ({ staff }) => {
      const partner: Partner = {
        id: id(100 + state.partners.length),
        name: input.name,
        kind: input.kind,
        country: input.country,
        city: input.city ?? "",
        website: input.website ?? "",
        contact_email: input.contact_email ?? "",
        audience_size: input.audience_size ?? 0,
        notes: input.notes ?? "",
        score: 40,
        stage: "spotted",
        reward: "",
        promo_code: null,
        last_contact_at: null,
        next_followup_at: null,
        followups: 0,
      };
      state.partners.unshift(partner);
      audit(staff, "marketing.partner.create", { type: "partner", id: partner.id }, null, { name: partner.name });
      return partner;
    }),

  updatePartner: (partnerId, patch, ctx) =>
    run(ctx, { permission: "marketing.manage" }, ({ staff }) => {
      const partner = state.partners.find((p) => p.id === partnerId);
      if (!partner) return problem(404, "not_found");
      const { stage, ...rest } = patch;
      Object.assign(partner, rest);
      if (stage && stage !== "agreed") partner.stage = stage;
      audit(staff, "marketing.partner.update", { type: "partner", id: partnerId }, null, { ...patch });
      return partner;
    }),

  publicationAction: (_id, _input, ctx) =>
    run<MarketingPublication>(ctx, { permission: "marketing.manage" }, () => problem(404, "not_found")),
  ads: (query, ctx) => run(ctx, { permission: "marketing.view" }, () => paginate([], query)),
  adAction: (_id, _action, ctx) =>
    run<AdCampaign>(ctx, { permission: "marketing.manage" }, () => problem(404, "not_found")),
  retention: (query, ctx) => run(ctx, { permission: "marketing.view" }, () => paginate([], query)),

  listening: (ctx) =>
    run(ctx, { permission: "marketing.view" }, () => ({
      survey_90d: { total: 210, promoters: 120, detractors: 30, sum: 1680 },
      reports: [],
      ambassadors: 12,
      founders: 112,
    })),
};

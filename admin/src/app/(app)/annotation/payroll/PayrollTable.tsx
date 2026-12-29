"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useMemo, useState } from "react";

import { Icon } from "@/components/icons/Icon";
import { useCan } from "@/components/providers/StaffProvider";
import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { DataTable, type Column } from "@/components/ui/DataTable";
import { SelectFilter } from "@/components/ui/Filters";
import { Tag } from "@/components/ui/Tags";
import { useToast } from "@/components/providers/ToastProvider";
import { useAction } from "@/hooks/use-action";
import type { components } from "@/lib/api/schema";
import { PAYROLL_STATUSES } from "@/lib/domain";
import { formatDate, formatNumber } from "@/lib/format";

import { cancelPaid, resendReport, viewProof } from "../actions";
import { formatUsd, PayrollStatusTag } from "../parts";
import { MarkPaidDialog } from "./MarkPaidDialog";

type Row = components["schemas"]["AdminPayrollRow"];

export function ResendReport({ week }: { week: string }) {
  const t = useTranslations("admin.annotation");
  const can = useCan();
  const { run } = useAction(resendReport);
  const toast = useToast();
  if (!can("annotation.payroll_manage")) return null;
  return (
    <ConfirmDialog
      trigger={
        <button type="button" className="btn">
          <Icon name="send" />
          {t("resend_report")}
        </button>
      }
      title={t("resend_report")}
      description={t("resend_report_body")}
      confirmLabel={t("resend_report")}
      onConfirm={async () => {
        const result = await run({ week });
        if (result.ok && "data" in result) {
          toast(result.data.sent ? t("report_sent_ok") : t("report_not_sent"), {
            tone: result.data.sent ? "success" : "error",
          });
        }
        return result.ok;
      }}
    />
  );
}

function ProofButton({ id }: { id: string }) {
  const t = useTranslations("admin.annotation");
  const { run, busy } = useAction(viewProof);
  const [url, setUrl] = useState<string | null>(null);
  if (url) {
    return (
      <a className="btn ghost sm" href={url} target="_blank" rel="noopener noreferrer">
        <Icon name="image" />
        {t("open_proof")}
      </a>
    );
  }
  return (
    <button
      type="button"
      className="btn ghost sm"
      disabled={busy}
      onClick={async () => {
        const result = await run({ id });
        if (result.ok && "data" in result) {
          setUrl(result.data.url);
          // L'URL signée expire : on la retire avant l'expiration.
          window.setTimeout(() => setUrl(null), Math.max(10, result.data.expires_in - 10) * 1000);
        }
      }}
    >
      <Icon name="eye" />
      {t("view_proof")}
    </button>
  );
}

function RowActions({ row }: { row: Row }) {
  const t = useTranslations("admin.annotation");
  const can = useCan();
  const cancel = useAction(cancelPaid);
  if (!can("annotation.payroll_manage")) return null;
  return (
    <div className="r">
      {row.status === "to_pay" ? <MarkPaidDialog row={row} /> : null}
      {row.payment || row.cancelled_payments ? <ProofButton id={row.id} /> : null}
      {row.status === "paid" ? (
        <ConfirmDialog
          trigger={
            <button type="button" className="btn ghost sm">
              {t("cancel_paid")}
            </button>
          }
          title={t("cancel_paid")}
          description={t("cancel_paid_body", { name: row.annotator.name, reference: row.payment?.reference ?? "" })}
          confirmLabel={t("cancel_paid")}
          danger
          requireReason
          onConfirm={async (reason) => (await cancel.run({ id: row.id, reason }, { success: t("action_done") })).ok}
        />
      ) : null}
    </div>
  );
}

export function PayrollTable({
  rows,
  total,
  page,
  pageSize,
}: {
  rows: Row[];
  total: number;
  page: number;
  pageSize: number;
}) {
  const t = useTranslations("admin.annotation");
  const tc = useTranslations("admin.common");

  const columns = useMemo<Column<Row>[]>(
    () => [
      {
        id: "annotator",
        header: t("col_annotator"),
        cell: ({ row }) => (
          <div>
            <Link href={`/annotation/${row.original.annotator.id}`} className="row-link">
              {row.original.annotator.name}
            </Link>
            <div className="faint small">{row.original.annotator.country}</div>
          </div>
        ),
      },
      {
        id: "payout",
        header: t("payout"),
        cell: ({ row }) =>
          row.original.payout ? (
            <div className="small">
              {row.original.payout.operator ? t(`operator_${row.original.payout.operator}`) : "—"}
              <div className="num faint">{row.original.payout.phone_masked ?? "—"}</div>
              {row.original.payout_changed ? <Tag tone="amber">{t("payout_changed")}</Tag> : null}
            </div>
          ) : (
            "—"
          ),
      },
      { id: "correct", header: t("correct"), cell: ({ row }) => formatNumber(row.original.correct_count) },
      {
        id: "total",
        header: t("total"),
        cell: ({ row }) => (
          <div className="num">
            {formatUsd(row.original.total_cents)}
            {row.original.carried_in_cents || row.original.adjustment_cents ? (
              <div className="faint small">
                {t("total_detail", {
                  earned: formatUsd(row.original.earned_cents),
                  carried: formatUsd(row.original.carried_in_cents),
                  adjustment: formatUsd(row.original.adjustment_cents),
                })}
              </div>
            ) : null}
            {row.original.over_cap ? <Tag tone="red">{t("over_cap")}</Tag> : null}
          </div>
        ),
      },
      {
        id: "status",
        header: t("col_status"),
        cell: ({ row }) => (
          <div>
            <PayrollStatusTag status={row.original.status} />
            {row.original.payment ? (
              <div className="faint small">
                {t("paid_detail", {
                  reference: row.original.payment.reference,
                  date: formatDate(row.original.payment.paid_on),
                  by: row.original.payment.recorded_by,
                })}
              </div>
            ) : null}
          </div>
        ),
      },
      { id: "actions", header: t("actions"), cell: ({ row }) => <RowActions row={row.original} /> },
    ],
    [t],
  );

  return (
    <DataTable
      caption={t("payroll_title")}
      columns={columns}
      data={rows}
      total={total}
      page={page}
      pageSize={pageSize}
      rowKey={(r) => r.id}
      empty={t("payroll_empty")}
      tools={
        <SelectFilter
          label={t("col_status")}
          param="status"
          allLabel={tc("all")}
          options={PAYROLL_STATUSES.map((v) => ({ value: v, label: t(`pay_${v}`) }))}
        />
      }
    />
  );
}

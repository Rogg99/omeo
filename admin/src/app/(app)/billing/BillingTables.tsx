"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useMemo, useState } from "react";

import { Icon } from "@/components/icons/Icon";
import { useCan } from "@/components/providers/StaffProvider";
import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { DataTable, type Column } from "@/components/ui/DataTable";
import { SearchFilter, SelectFilter } from "@/components/ui/Filters";
import { PaymentStatusTag, SubscriptionStatusTag } from "@/components/ui/Tags";
import { useAction } from "@/hooks/use-action";
import type { components } from "@/lib/api/schema";
import { CHANNELS, PAYMENT_STATUSES, SUBSCRIPTION_STATUSES } from "@/lib/domain";
import { formatDate, formatDateTime } from "@/lib/format";

import { refundPayment } from "./actions";

type Sub = components["schemas"]["AdminSubscriptionRow"];
type Pay = components["schemas"]["AdminPaymentRow"];
type TableProps<T> = { rows: T[]; total: number; page: number; pageSize: number };

function UserCell({ id, email }: { id?: string; email?: string }) {
  if (!id) return <>{email ?? "—"}</>;
  return (
    <Link href={`/users/${id}`} className="row-link">
      {email ?? id.slice(0, 8)}
    </Link>
  );
}

function useChannelFilter() {
  const t = useTranslations("admin.billing");
  const tc = useTranslations("admin.common");
  return (
    <SelectFilter
      label={t("col_channel")}
      param="channel"
      allLabel={tc("all")}
      options={CHANNELS.map((v) => ({ value: v, label: t(`channel_${v}`) }))}
    />
  );
}

export function SubscriptionsTable({ rows, total, page, pageSize }: TableProps<Sub>) {
  const t = useTranslations("admin.billing");
  const tc = useTranslations("admin.common");
  const channelFilter = useChannelFilter();
  const columns = useMemo<Column<Sub>[]>(
    () => [
      {
        id: "user",
        header: t("col_user"),
        cell: ({ row }) => <UserCell id={row.original.user_id} email={row.original.user_email} />,
      },
      { id: "plan", header: t("col_plan"), cell: ({ row }) => row.original.plan_code },
      { id: "channel", header: t("col_channel"), cell: ({ row }) => t(`channel_${row.original.channel}`) },
      {
        id: "status",
        header: t("col_status"),
        cell: ({ row }) => <SubscriptionStatusTag status={row.original.status} />,
      },
      {
        id: "period_end",
        header: t("col_period_end"),
        cell: ({ row }) => (
          <span className="num">
            {formatDate(row.original.current_period_end)}
            {row.original.auto_renew === false ? <span className="faint small"> · {t("no_renew")}</span> : null}
          </span>
        ),
      },
      { id: "created_at", header: t("col_created"), cell: ({ row }) => formatDate(row.original.created_at) },
    ],
    [t],
  );
  return (
    <DataTable
      caption={t("tab_subscriptions")}
      columns={columns}
      data={rows}
      total={total}
      page={page}
      pageSize={pageSize}
      rowKey={(r) => r.id}
      empty={t("empty_subscriptions")}
      tools={
        <>
          <SearchFilter label={t("search")} />
          <SelectFilter
            label={t("col_status")}
            param="status"
            allLabel={tc("all")}
            options={SUBSCRIPTION_STATUSES.map((v) => ({ value: v, label: t(`sub_status_${v}`) }))}
          />
          {channelFilter}
        </>
      }
    />
  );
}

export function PaymentsTable({ rows, total, page, pageSize }: TableProps<Pay>) {
  const t = useTranslations("admin.billing");
  const tc = useTranslations("admin.common");
  const can = useCan();
  const channelFilter = useChannelFilter();
  const canRefund = can("billing.refund");
  const columns = useMemo<Column<Pay>[]>(
    () => [
      {
        id: "paid_at",
        header: t("col_paid_at"),
        cell: ({ row }) => <span className="num">{formatDateTime(row.original.paid_at)}</span>,
      },
      {
        id: "user",
        header: t("col_user"),
        cell: ({ row }) => <UserCell id={row.original.user_id} email={row.original.user_email} />,
      },
      {
        id: "description",
        header: t("col_description"),
        cell: ({ row }) => (
          <div>
            {row.original.description ?? "—"}
            {row.original.external_id ? <div className="faint small">{row.original.external_id}</div> : null}
          </div>
        ),
      },
      { id: "channel", header: t("col_channel"), cell: ({ row }) => t(`channel_${row.original.channel}`) },
      {
        id: "amount",
        header: t("col_amount"),
        cell: ({ row }) => (
          <span className="num">
            {row.original.amount.formatted}
            {row.original.refunded?.amount_cents ? (
              <div className="faint small">
                {t("refunded_amount", { amount: row.original.refunded.formatted ?? "" })}
              </div>
            ) : null}
          </span>
        ),
      },
      { id: "status", header: t("col_status"), cell: ({ row }) => <PaymentStatusTag status={row.original.status} /> },
      {
        id: "actions",
        header: tc("actions"),
        cell: ({ row }) =>
          canRefund && row.original.channel === "web" && row.original.refundable ? (
            <RefundButton payment={row.original} />
          ) : null,
      },
    ],
    [t, tc, canRefund],
  );
  return (
    <DataTable
      caption={t("tab_payments")}
      columns={columns}
      data={rows}
      total={total}
      page={page}
      pageSize={pageSize}
      rowKey={(r) => r.id}
      empty={t("empty_payments")}
      tools={
        <>
          <SelectFilter
            label={t("col_status")}
            param="status"
            allLabel={tc("all")}
            options={PAYMENT_STATUSES.map((v) => ({ value: v, label: t(`pay_status_${v}`) }))}
          />
          {channelFilter}
        </>
      }
    />
  );
}

/** Remboursement total par défaut (recopier l'email), ou partiel (montant en dollars). */
function RefundButton({ payment }: { payment: Pay }) {
  const t = useTranslations("admin.billing");
  const { run } = useAction(refundPayment);
  const remaining = payment.amount.amount_cents - (payment.refunded?.amount_cents ?? 0);
  const [amount, setAmount] = useState((remaining / 100).toFixed(2));
  const cents = Math.round(Number(amount.replace(",", ".")) * 100);
  const valid = Number.isFinite(cents) && cents >= 1 && cents <= remaining;
  const full = cents === remaining;

  return (
    <ConfirmDialog
      trigger={
        <button type="button" className="btn sm ghost">
          <Icon name="receipt" />
          {t("refund")}
        </button>
      }
      title={t("refund_title")}
      description={t("refund_body", { amount: payment.amount.formatted ?? "", email: payment.user_email ?? "—" })}
      confirmLabel={t("refund")}
      danger
      requireReason
      confirmValue={full ? payment.user_email : undefined}
      canConfirm={valid}
      onConfirm={async (reason) => {
        const result = await run(
          {
            id: payment.id,
            reason,
            amount_cents: cents,
            ...(full && payment.user_email ? { confirm: payment.user_email } : {}),
          },
          { success: t("refund_done") },
        );
        return result.ok;
      }}
    >
      <div className="f">
        <label htmlFor={`refund-${payment.id}`}>{t("refund_amount", { max: (remaining / 100).toFixed(2) })}</label>
        <input
          id={`refund-${payment.id}`}
          inputMode="decimal"
          value={amount}
          onChange={(e) => setAmount(e.target.value)}
          aria-invalid={!valid}
        />
      </div>
    </ConfirmDialog>
  );
}

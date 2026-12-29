import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { Kpi } from "@/components/ui/Kpi";
import { PageHeader } from "@/components/ui/PageHeader";
import { PAYROLL_STATUSES } from "@/lib/domain";
import { formatDate, formatDateTime } from "@/lib/format";
import { isoDate, oneOf, pageOf, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { formatUsd } from "../parts";
import { PayrollTable, ResendReport } from "./PayrollTable";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("annotation_payroll") };
}

function shift(day: string, days: number): string {
  return new Date(Date.parse(`${day}T00:00:00Z`) + days * 86_400_000).toISOString().slice(0, 10);
}

/**
 * Paie des annotateurs (F16), semaine par semaine. Omeo ne paie jamais : la finance paie à côté puis
 * enregistre le paiement (référence et preuve). Numéros toujours masqués ici, en clair seulement dans
 * le rapport Telegram de la finance.
 */
export default async function PayrollPage({ searchParams }: PageProps<"/annotation/payroll">) {
  const { ctx } = await requirePermission("annotation.payroll_view");
  const params = (await searchParams) as RawParams;
  const t = await getTranslations("admin.annotation");
  const tn = await getTranslations("admin.nav");
  const week = isoDate(params, "week");
  const data = await load(
    source.annotation.payroll({ ...pageOf(params), week, status: oneOf(params, "status", PAYROLL_STATUSES) }, ctx),
  );
  const { summary } = data;

  return (
    <div className="page">
      <PageHeader
        crumbs={[{ href: "/annotation", label: tn("annotation") }]}
        title={t("payroll_title")}
        subtitle={t("payroll_subtitle", { start: formatDate(summary.week_start), end: formatDate(summary.week_end) })}
        actions={
          <div className="r">
            <Link className="btn ghost" href={`/annotation/payroll?week=${shift(summary.week_start, -7)}`}>
              {t("previous_week")}
            </Link>
            <Link className="btn ghost" href={`/annotation/payroll?week=${shift(summary.week_start, 7)}`}>
              {t("next_week")}
            </Link>
            <ResendReport week={summary.week_start} />
          </div>
        }
      />
      <div className="g4 grid">
        <Kpi label={t("to_pay_total")} value={formatUsd(summary.to_pay_cents)} icon="dollar" />
        <Kpi label={t("paid_total")} value={formatUsd(summary.paid_cents)} icon="check" />
        <Kpi label={t("statements_count")} value={data.count} icon="receipt" />
        <Kpi
          label={t("report_sent")}
          value={<span className="small">{summary.report_sent_at ? formatDateTime(summary.report_sent_at) : "—"}</span>}
          icon="send"
        />
      </div>
      <PayrollTable rows={data.results} total={data.count} page={data.page} pageSize={data.page_size} />
    </div>
  );
}

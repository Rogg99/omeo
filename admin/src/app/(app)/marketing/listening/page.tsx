import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { Kpi } from "@/components/ui/Kpi";
import { PageHeader } from "@/components/ui/PageHeader";
import { formatNumber } from "@/lib/format";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { MarketingTabs } from "../MarketingTabs";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.marketing"))("tab_listening") };
}

/** Écoute : sondage sur 90 jours, rapports mensuels, ambassadeurs et fondateurs. */
export default async function ListeningPage() {
  const { ctx } = await requirePermission("marketing.view");
  const t = await getTranslations("admin.marketing");
  const data = await load(source.marketing.listening(ctx));
  const s = data.survey_90d;
  const total = s.total ?? 0;
  const nps = total ? Math.round((((s.promoters ?? 0) - (s.detractors ?? 0)) / total) * 100) : null;
  const average = total && s.sum !== null && s.sum !== undefined ? s.sum / total : null;
  return (
    <div className="page">
      <PageHeader title={t("tab_listening")} subtitle={t("listening_sub")} />
      <MarketingTabs current="/listening" />
      <div className="g4 grid">
        <Kpi icon="thumbUp" label={t("nps")} value={nps === null ? "—" : String(nps)} />
        <Kpi icon="pulse" label={t("survey_answers")} value={formatNumber(total)} />
        <Kpi icon="sparkles" label={t("survey_average")} value={average === null ? "—" : formatNumber(average, 1)} />
        <Kpi icon="award" label={t("ambassadors")} value={formatNumber(data.ambassadors)} />
      </div>
      <section className="card" aria-labelledby="mkt-reports" style={{ marginTop: 16 }}>
        <div className="ch">
          <h3 id="mkt-reports">{t("reports")}</h3>
        </div>
        {data.reports.length === 0 ? <p className="faint">{t("no_report")}</p> : null}
        {data.reports.map((r) => (
          <details key={r.month} className="list-i" style={{ display: "block" }}>
            <summary className="bold">{r.month}</summary>
            <pre className="small" style={{ whiteSpace: "pre-wrap" }}>
              {JSON.stringify(r.body, null, 2)}
            </pre>
          </details>
        ))}
      </section>
    </div>
  );
}

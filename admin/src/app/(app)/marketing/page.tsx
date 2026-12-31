import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { Kpi } from "@/components/ui/Kpi";
import { PageHeader } from "@/components/ui/PageHeader";
import { Tag } from "@/components/ui/Tags";
import { formatNumber } from "@/lib/format";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { MarketingTabs } from "./MarketingTabs";
import { DecisionButtons, FreezeForm, LiftFreezeButton, MomentPromoEditor, MomentToggle } from "./MarketingActions";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("marketing") };
}

/** Moteur marketing : entonnoir, décisions en attente, calendrier des moments, gels pays, partenaires, écoute. */
export default async function MarketingPage() {
  const { ctx, can } = await requirePermission("marketing.view");
  const t = await getTranslations("admin.marketing");
  const year = new Date().getFullYear();
  const [overview, decisions, moments, nextMoments, freezes, partners, listening] = await Promise.all([
    load(source.marketing.overview(ctx)),
    load(source.marketing.decisions({ outcome: "pending", page: 1 }, ctx)),
    load(source.marketing.moments(year, ctx)),
    load(source.marketing.moments(year + 1, ctx)),
    load(source.marketing.freezes(ctx)),
    load(source.marketing.partners({ page: 1 }, ctx)),
    load(source.marketing.listening(ctx)),
  ]);
  const manage = can("marketing.manage");
  const today = new Date().toISOString().slice(0, 10);
  const upcoming = [...moments.items, ...nextMoments.items].filter((m) => m.ends_on >= today).slice(0, 12);
  const survey = listening.survey_90d;
  const nps = survey.total
    ? Math.round((((survey.promoters ?? 0) - (survey.detractors ?? 0)) / survey.total) * 100)
    : null;

  return (
    <div className="page">
      <PageHeader title={t("title")} subtitle={t("subtitle")} />
      <MarketingTabs current="" />

      <div className="g4 grid">
        <Kpi icon="users" label={t("signups")} value={formatNumber(overview.funnel.signups)} />
        <Kpi icon="camera" label={t("first_scan")} value={formatNumber(overview.funnel.first_scan)} />
        <Kpi icon="crown" label={t("subscribers")} value={formatNumber(overview.funnel.subscribers)} />
        <Kpi icon="alert" label={t("at_risk")} value={formatNumber(overview.at_risk)} />
        <Kpi
          icon="gift"
          label={t("retention_offers")}
          value={`${formatNumber(overview.retention.accepted)} / ${formatNumber(overview.retention.offered)}`}
        />
        <Kpi icon="thumbUp" label={t("nps")} value={nps === null ? "—" : String(nps)} />
        <Kpi icon="award" label={t("ambassadors")} value={formatNumber(listening.ambassadors)} />
        <Kpi icon="flag" label={t("founders")} value={formatNumber(listening.founders)} />
      </div>

      <div className="g-21 grid" style={{ marginTop: 16 }}>
        <section className="card" aria-labelledby="mkt-decisions">
          <div className="ch">
            <h3 id="mkt-decisions">{t("decisions", { count: decisions.count })}</h3>
          </div>
          {decisions.results.length === 0 ? <p className="faint">{t("no_decision")}</p> : null}
          {decisions.results.map((d) => (
            <div key={d.id} className="list-i">
              <span style={{ flex: 1 }}>
                <b>{t.has(`action_${d.action}`) ? t(`action_${d.action}`) : d.action}</b>{" "}
                <Tag tone={d.level === "critical" ? "red" : "amber"}>{t(`level_${d.level}`)}</Tag>
                <div className="faint small">{JSON.stringify(d.detail)}</div>
              </span>
              {manage ? <DecisionButtons id={d.id} /> : null}
            </div>
          ))}
        </section>

        <section className="card" aria-labelledby="mkt-sources">
          <div className="ch">
            <h3 id="mkt-sources">{t("sources")}</h3>
          </div>
          {overview.sources.map((s) => (
            <div key={s.source} className="list-i">
              <span style={{ flex: 1 }}>{s.source || t("source_direct")}</span>
              <b className="num">{formatNumber(s.n)}</b>
            </div>
          ))}
        </section>
      </div>

      <div className="g-21 grid" style={{ marginTop: 16 }}>
        <section className="card" aria-labelledby="mkt-moments">
          <div className="ch">
            <h3 id="mkt-moments">{t("moments")}</h3>
          </div>
          {upcoming.length === 0 ? <p className="faint">{t("no_moment")}</p> : null}
          {upcoming.map((m) => (
            <div key={m.id} className="list-i" style={{ flexWrap: "wrap" }}>
              <span style={{ width: 110 }} className="num small">
                {m.starts_on}
              </span>
              <span style={{ flex: 1 }}>
                <b>{m.title.fr ?? m.code}</b> {m.is_lunar ? <Tag tone="blue">{t("lunar")}</Tag> : null}{" "}
                {m.countries.length ? <span className="faint small">{m.countries.join(", ")}</span> : null}
              </span>
              <Tag tone={m.status === "suspended" ? "orange" : "green"}>{t(`status_${m.status}`)}</Tag>
              {manage && (m.status === "planned" || m.status === "suspended") ? (
                <MomentToggle id={m.id} suspended={m.status === "suspended"} />
              ) : null}
              {manage && m.status !== "done" ? <MomentPromoEditor moment={m} /> : null}
            </div>
          ))}
        </section>

        <section className="card stack" aria-labelledby="mkt-freezes">
          <div className="ch">
            <h3 id="mkt-freezes">{t("freezes")}</h3>
          </div>
          <p className="faint small">{t("freezes_help")}</p>
          {freezes.items
            .filter((f) => !f.lifted_at)
            .map((f) => (
              <div key={f.country} className="list-i">
                <b style={{ width: 40 }}>{f.country}</b>
                <span style={{ flex: 1 }} className="small">
                  {f.reason}
                </span>
                {manage ? <LiftFreezeButton country={f.country} /> : null}
              </div>
            ))}
          {manage ? <FreezeForm /> : null}
        </section>
      </div>

      <section className="card" aria-labelledby="mkt-partners" style={{ marginTop: 16 }}>
        <div className="ch">
          <h3 id="mkt-partners">{t("partners", { count: partners.count })}</h3>
        </div>
        {partners.results.map((p) => (
          <div key={p.id} className="list-i">
            <span style={{ flex: 1 }}>
              <b>{p.name}</b> <span className="faint small">{[p.city, p.country].filter(Boolean).join(", ")}</span>
            </span>
            <span className="num small">{t("score", { score: p.score })}</span>
            <Tag>{t(`stage_${p.stage}`)}</Tag>
          </div>
        ))}
      </section>
    </div>
  );
}

import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { Bar, Kpi } from "@/components/ui/Kpi";
import { PageHeader } from "@/components/ui/PageHeader";
import { Tag } from "@/components/ui/Tags";
import { formatDate, formatDateTime, formatNumber } from "@/lib/format";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { formatUsd, PayrollStatusTag, TierBadge, Trend } from "../parts";
import { AnnotatorActions } from "./AnnotatorActions";

export async function generateMetadata({ params }: PageProps<"/annotation/[id]">): Promise<Metadata> {
  const { id } = await params;
  return { title: `${(await getTranslations("admin.nav"))("annotation")} · ${id.slice(0, 8)}` };
}

/** Fiche annotateur (F16) : courbe, répartition, contrôles, plats ratés, avertissements, historique, paie. */
export default async function AnnotatorPage({ params }: PageProps<"/annotation/[id]">) {
  const { ctx } = await requirePermission("annotation.view");
  const { id } = await params;
  const [a, t, tn] = await Promise.all([
    load(source.annotation.get(id, ctx)),
    getTranslations("admin.annotation"),
    getTranslations("admin.nav"),
  ]);
  const judged = a.breakdown.correct + a.breakdown.wrong + a.breakdown.skip;

  return (
    <div className="page">
      <PageHeader
        crumbs={[{ href: "/annotation", label: tn("annotation") }]}
        title={a.name}
        subtitle={t("detail_subtitle", { email: a.email, country: a.country, date: formatDate(a.since) })}
        actions={
          <AnnotatorActions annotator={{ id: a.id, name: a.name, status: a.status, isValidator: a.is_validator }} />
        }
      />

      <div className="g4 grid">
        <Kpi
          label={t("col_score")}
          value={a.score_percent === null ? "—" : `${a.score_percent} %`}
          delta={<Trend points={a.trend_points} />}
        />
        <Kpi label={t("control_rate")} value={a.control_rate_percent === null ? "—" : `${a.control_rate_percent} %`} />
        <Kpi
          label={t("median_time")}
          value={
            a.median_review_ms === null ? "—" : t("seconds", { value: formatNumber(a.median_review_ms / 1000, 1) })
          }
        />
        <Kpi
          label={t("col_week")}
          value={formatUsd(a.week_earned_cents)}
          delta={t("week_value", { reviews: a.week_reviews, correct: a.week_correct })}
        />
      </div>

      <div className="g-21 grid">
        <div className="stack">
          <section className="card">
            <div className="ch">
              <h3>{t("history")}</h3>
              <div className="r">
                <TierBadge tier={a.tier} />
                {a.status === "suspended" ? (
                  <Tag tone="red">{t(`suspended_${a.suspended_reason ?? "team"}`)}</Tag>
                ) : null}
              </div>
            </div>
            {a.history.length ? (
              <table className="tbl">
                <caption className="sr-only">{t("history")}</caption>
                <thead>
                  <tr>
                    <th scope="col">{t("day")}</th>
                    <th scope="col">{t("col_score")}</th>
                    <th scope="col">{t("col_tier")}</th>
                  </tr>
                </thead>
                <tbody>
                  {a.history
                    .slice(-14)
                    .reverse()
                    .map((h) => (
                      <tr key={h.day}>
                        <td>{formatDate(h.day)}</td>
                        <td>
                          {h.score_percent === null ? (
                            "—"
                          ) : (
                            <div className="row">
                              <Bar ratio={h.score_percent / 100} label={`${h.score_percent} %`} />
                              <span className="num">{h.score_percent} %</span>
                            </div>
                          )}
                        </td>
                        <td>
                          <TierBadge tier={h.tier} />
                        </td>
                      </tr>
                    ))}
                </tbody>
              </table>
            ) : (
              <p className="faint">{t("no_history")}</p>
            )}
          </section>

          <section className="card">
            <div className="ch">
              <h3>{t("statements")}</h3>
            </div>
            {a.statements.length ? (
              <table className="tbl">
                <caption className="sr-only">{t("statements")}</caption>
                <thead>
                  <tr>
                    <th scope="col">{t("week")}</th>
                    <th scope="col">{t("correct")}</th>
                    <th scope="col">{t("total")}</th>
                    <th scope="col">{t("col_status")}</th>
                  </tr>
                </thead>
                <tbody>
                  {a.statements.map((s) => (
                    <tr key={s.id}>
                      <td>{formatDate(s.week_start)}</td>
                      <td className="num">{formatNumber(s.correct_count)}</td>
                      <td className="num">{formatUsd(s.total_cents)}</td>
                      <td>
                        <PayrollStatusTag status={s.status} />
                        {s.payment ? <div className="faint small">{s.payment.reference}</div> : null}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            ) : (
              <p className="faint">{t("no_statements")}</p>
            )}
          </section>

          <section className="card">
            <div className="ch">
              <h3>{t("events")}</h3>
            </div>
            {a.events.length ? (
              <ul className="stack small">
                {a.events.map((e) => (
                  <li key={`${e.action}-${e.created_at}`}>
                    <span className="faint">{formatDateTime(e.created_at)}</span> ·{" "}
                    {t(`event_${e.action.replace("annotation.", "")}`)}
                    {typeof e.after.action === "string" ? ` · ${t(`action_${e.after.action}`)}` : ""}
                    {typeof e.after.tier === "string" ? ` → ${e.after.tier}` : ""}
                    {e.reason ? <div className="faint">« {e.reason} »</div> : null}
                  </li>
                ))}
              </ul>
            ) : (
              <p className="faint">{t("no_events")}</p>
            )}
          </section>
        </div>

        <div className="stack">
          <section className="card">
            <div className="ch">
              <h3>{t("breakdown")}</h3>
            </div>
            <dl className="kv">
              {(["correct", "wrong", "skip"] as const).map((k) => (
                <div key={k} style={{ display: "contents" }}>
                  <dt>{t(`breakdown_${k}`)}</dt>
                  <dd className="num">
                    {formatNumber(a.breakdown[k])}
                    {judged ? (
                      <Bar ratio={a.breakdown[k] / judged} label={`${Math.round((a.breakdown[k] / judged) * 100)} %`} />
                    ) : null}
                  </dd>
                </div>
              ))}
            </dl>
          </section>

          <section className="card">
            <div className="ch">
              <h3>{t("weak_dishes")}</h3>
            </div>
            {a.weak_dishes.length ? (
              <ul className="small">
                {a.weak_dishes.map((d) => (
                  <li key={d.label}>
                    {d.label} · <span className="num">{t("mistakes", { count: d.mistakes })}</span>
                  </li>
                ))}
              </ul>
            ) : (
              <p className="faint">—</p>
            )}
          </section>

          <section className="card">
            <div className="ch">
              <h3>{t("warnings")}</h3>
            </div>
            {a.warnings.length ? (
              <ul className="small">
                {a.warnings.map((w) => (
                  <li key={`${w.kind}-${w.created_at}`}>
                    {t(`warning_${w.kind}`)} · <span className="faint">{formatDateTime(w.created_at)}</span>
                  </li>
                ))}
              </ul>
            ) : (
              <p className="faint">{t("no_warnings")}</p>
            )}
          </section>

          <section className="card">
            <div className="ch">
              <h3>{t("payout")}</h3>
            </div>
            {a.payout ? (
              <dl className="kv">
                <dt>{t("operator")}</dt>
                <dd>{a.payout.operator ? t(`operator_${a.payout.operator}`) : "—"}</dd>
                <dt>{t("phone")}</dt>
                <dd className="num">{a.payout.phone_masked ?? "—"}</dd>
                <dt>{t("verified")}</dt>
                <dd>{a.payout.verified ? <Tag tone="green">{t("yes")}</Tag> : <Tag tone="amber">{t("no")}</Tag>}</dd>
                <dt>{t("changed_at")}</dt>
                <dd>{formatDate(a.payout.changed_at)}</dd>
              </dl>
            ) : (
              <p className="faint">{t("no_payout")}</p>
            )}
            <p className="faint small">{t("phone_masked_note")}</p>
          </section>

          <section className="card">
            <div className="ch">
              <h3>{t("adjustments")}</h3>
            </div>
            {a.adjustments.length ? (
              <ul className="small">
                {a.adjustments.map((j) => (
                  <li key={j.created_at}>
                    <span className="num">{formatUsd(j.cents)}</span> · {j.reason} ·{" "}
                    <span className="faint">{j.applied ? t("applied") : t("pending")}</span>
                  </li>
                ))}
              </ul>
            ) : (
              <p className="faint">—</p>
            )}
          </section>
        </div>
      </div>
    </div>
  );
}

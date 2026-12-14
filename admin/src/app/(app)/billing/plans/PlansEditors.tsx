"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { Icon } from "@/components/icons/Icon";
import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { Tag } from "@/components/ui/Tags";
import { useAction } from "@/hooks/use-action";
import type { components } from "@/lib/api/schema";
import { TIERS } from "@/lib/domain";

import { replaceQuotas, updatePlan } from "../actions";

type Plan = components["schemas"]["AdminPlan"];
type Rule = components["schemas"]["QuotaRule"];

const FEATURES = ["photo_analysis", "text_analysis", "challenges_active"] as const satisfies readonly Rule["feature"][];
const PERIODS = ["day", "month", "trial"] as const satisfies readonly Rule["period"][];

const dollars = (cents: number | undefined) => (cents === undefined ? "—" : `$${(cents / 100).toFixed(2)}`);

export function PlansTable({ plans, canEdit }: { plans: Plan[]; canEdit: boolean }) {
  const t = useTranslations("admin.billing");
  return (
    <section className="card">
      <div className="ch">
        <h3>{t("plans")}</h3>
      </div>
      <div className="tbl-scroll">
        <table>
          <caption className="sr-only">{t("plans")}</caption>
          <thead>
            <tr>
              <th>{t("col_plan")}</th>
              <th>{t("col_price")}</th>
              <th>{t("col_interval")}</th>
              <th>{t("col_store_ids")}</th>
              <th>{t("col_status")}</th>
              {canEdit ? (
                <th>
                  <span className="sr-only">{t("edit")}</span>
                </th>
              ) : null}
            </tr>
          </thead>
          <tbody>
            {plans.map((p) => (
              <tr key={p.code}>
                <td>
                  <b>{p.name?.fr ?? p.code}</b>
                  <div className="faint small">{p.code}</div>
                </td>
                <td className="num">{dollars(p.price_cents)}</td>
                <td>{p.interval ? t(`interval_${p.interval}`) : "—"}</td>
                <td className="small">
                  {[p.store_product_ids?.google, p.store_product_ids?.apple].filter(Boolean).join(" · ") || "—"}
                  <div className="faint">
                    {t("web_chariow")} : {p.web_product_ids?.chariow || "—"} · {t("web_stripe")} :{" "}
                    {p.web_product_ids?.stripe || "—"}
                  </div>
                </td>
                <td>
                  <span className="r">
                    {p.active === false ? <Tag>{t("inactive")}</Tag> : <Tag tone="green">{t("active")}</Tag>}
                    {p.is_featured ? <Tag tone="blue">{t("featured")}</Tag> : null}
                    {p.is_public ? <Tag tone="blue">{t("public")}</Tag> : null}
                  </span>
                </td>
                {canEdit ? (
                  <td>
                    <PlanEdit plan={p} />
                  </td>
                ) : null}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </section>
  );
}

function PlanEdit({ plan }: { plan: Plan }) {
  const t = useTranslations("admin.billing");
  const { run } = useAction(updatePlan);
  const [price, setPrice] = useState(((plan.price_cents ?? 0) / 100).toFixed(2));
  const [active, setActive] = useState(plan.active !== false);
  const [featured, setFeatured] = useState(Boolean(plan.is_featured));
  const [chariow, setChariow] = useState(plan.web_product_ids?.chariow ?? "");
  const [stripe, setStripe] = useState(plan.web_product_ids?.stripe ?? "");
  const [isPublic, setIsPublic] = useState(Boolean(plan.is_public));
  const cents = Math.round(Number(price.replace(",", ".")) * 100);
  const valid = Number.isFinite(cents) && cents >= 0;

  return (
    <ConfirmDialog
      trigger={
        <button type="button" className="btn sm ghost">
          <Icon name="edit" />
          {t("edit")}
        </button>
      }
      title={t("plan_edit_title", { code: plan.code ?? "" })}
      description={t("four_eyes_hint")}
      confirmLabel={t("submit")}
      canConfirm={valid}
      onConfirm={async () => {
        const result = await run(
          {
            code: plan.code ?? "",
            price_cents: cents,
            active,
            is_featured: featured,
            is_public: isPublic,
            web_product_ids: { chariow: chariow.trim(), stripe: stripe.trim() },
          },
          { success: t("saved") },
        );
        return result.ok;
      }}
    >
      <div className="f">
        <label htmlFor={`price-${plan.code}`}>{t("price_usd")}</label>
        <input
          id={`price-${plan.code}`}
          inputMode="decimal"
          value={price}
          onChange={(e) => setPrice(e.target.value)}
          aria-invalid={!valid}
        />
      </div>
      {plan.price_cents ? (
        <>
          <div className="f">
            <label htmlFor={`chariow-${plan.code}`}>{t("web_chariow")}</label>
            <input
              id={`chariow-${plan.code}`}
              type="url"
              placeholder="https://…/prd_…"
              value={chariow}
              onChange={(e) => setChariow(e.target.value)}
            />
            <p className="faint small">{t("web_chariow_hint")}</p>
          </div>
          <div className="f">
            <label htmlFor={`stripe-${plan.code}`}>{t("web_stripe")}</label>
            <input
              id={`stripe-${plan.code}`}
              placeholder="price_…"
              value={stripe}
              onChange={(e) => setStripe(e.target.value)}
            />
          </div>
        </>
      ) : null}
      <label className="row">
        <input type="checkbox" checked={active} onChange={(e) => setActive(e.target.checked)} />
        {t("active")}
      </label>
      <label className="row">
        <input type="checkbox" checked={featured} onChange={(e) => setFeatured(e.target.checked)} />
        {t("featured")}
      </label>
      <label className="row">
        <input type="checkbox" checked={isPublic} onChange={(e) => setIsPublic(e.target.checked)} />
        {t("public")}
      </label>
    </ConfirmDialog>
  );
}

/** Grille fonctionnalité × offre ; une limite vide signifie « illimité ». */
export function QuotasEditor({ rules, canEdit }: { rules: Rule[]; canEdit: boolean }) {
  const t = useTranslations("admin.billing");
  const { run, busy } = useAction(replaceQuotas);
  const [draft, setDraft] = useState(rules);
  const dirty = JSON.stringify(draft) !== JSON.stringify(rules);

  const find = (tier: Rule["plan_tier"], feature: Rule["feature"]) =>
    draft.find((r) => r.plan_tier === tier && r.feature === feature);
  const patch = (tier: Rule["plan_tier"], feature: Rule["feature"], change: Partial<Rule>) =>
    setDraft((list) => {
      const existing = list.find((r) => r.plan_tier === tier && r.feature === feature);
      if (existing) return list.map((r) => (r === existing ? { ...r, ...change } : r));
      return [...list, { plan_tier: tier, feature, limit: null, period: "day", ...change }];
    });

  return (
    <section className="card">
      <div className="ch">
        <h3>{t("quotas")}</h3>
        {canEdit ? (
          <div className="r">
            <button type="button" className="btn ghost" disabled={!dirty || busy} onClick={() => setDraft(rules)}>
              {t("reset")}
            </button>
            <button
              type="button"
              className="btn primary"
              disabled={!dirty || busy}
              onClick={() => void run({ rules: draft }, { success: t("saved") })}
            >
              {t("submit")}
            </button>
          </div>
        ) : null}
      </div>
      <p className="faint small">{t("quotas_hint")}</p>
      <div className="tbl-scroll">
        <table>
          <caption className="sr-only">{t("quotas")}</caption>
          <thead>
            <tr>
              <th>{t("col_feature")}</th>
              {TIERS.map((tier) => (
                <th key={tier}>{t(`tier_${tier}`)}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {FEATURES.map((feature) => (
              <tr key={feature}>
                <th scope="row">{t(`feature_${feature}`)}</th>
                {TIERS.map((tier) => {
                  const rule = find(tier, feature);
                  const label = `${t(`feature_${feature}`)} · ${t(`tier_${tier}`)}`;
                  return (
                    <td key={tier}>
                      {canEdit ? (
                        <div className="row">
                          <input
                            type="number"
                            min={0}
                            aria-label={label}
                            placeholder="∞"
                            style={{ width: 80 }}
                            value={rule?.limit ?? ""}
                            onChange={(e) =>
                              patch(tier, feature, {
                                limit: e.target.value === "" ? null : Math.max(0, Math.round(Number(e.target.value))),
                              })
                            }
                          />
                          <select
                            aria-label={`${label} · ${t("col_period")}`}
                            value={rule?.period ?? "day"}
                            onChange={(e) => patch(tier, feature, { period: e.target.value as Rule["period"] })}
                          >
                            {PERIODS.map((p) => (
                              <option key={p} value={p}>
                                {t(`period_${p}`)}
                              </option>
                            ))}
                          </select>
                        </div>
                      ) : rule ? (
                        `${rule.limit ?? "∞"} / ${t(`period_${rule.period}`)}`
                      ) : (
                        "—"
                      )}
                    </td>
                  );
                })}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </section>
  );
}

"use client";

import { useRouter } from "next/navigation";
import { useTranslations } from "next-intl";
import { useEffect, useState } from "react";

import { Icon } from "@/components/icons/Icon";
import { useCan } from "@/components/providers/StaffProvider";
import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { useAction } from "@/hooks/use-action";
import type { components } from "@/lib/api/schema";
import { COUNTRIES, GOALS, TIERS } from "@/lib/domain";
import { formatNumber } from "@/lib/format";
import { direction, LOCALES, type Locale } from "@/lib/locales";

import { campaignAction, campaignAudience, saveCampaign } from "./actions";

type S = components["schemas"];
type Campaign = S["Campaign"];
type Segment = S["Segment"];

const EMPTY_SEGMENT: Segment = { locales: [], countries: [], tiers: [], goals: [], inactive_days_min: null };

/** Cases à cocher pour une liste de valeurs du segment ; aucune case = tout le monde. */
function Choices<T extends string>({
  legend,
  values,
  selected,
  label,
  onChange,
  disabled,
}: {
  legend: string;
  values: readonly T[];
  selected: T[] | undefined;
  label: (v: T) => string;
  onChange: (next: T[]) => void;
  disabled: boolean;
}) {
  const list = selected ?? [];
  return (
    <fieldset className="f">
      <legend>{legend}</legend>
      <div className="row" style={{ flexWrap: "wrap" }}>
        {values.map((v) => (
          <label key={v} className="row small">
            <input
              type="checkbox"
              disabled={disabled}
              checked={list.includes(v)}
              onChange={(e) => onChange(e.target.checked ? [...list, v] : list.filter((x) => x !== v))}
            />
            {label(v)}
          </label>
        ))}
      </div>
    </fieldset>
  );
}

/** ISO (UTC) → valeur d'un champ datetime-local (heure locale du navigateur), et retour. */
const toLocalInput = (iso: string | null | undefined) => {
  if (!iso) return "";
  const d = new Date(iso);
  return new Date(d.getTime() - d.getTimezoneOffset() * 60_000).toISOString().slice(0, 16);
};
const fromLocalInput = (value: string) => (value ? new Date(value).toISOString() : null);

export function CampaignEditor({ campaign }: { campaign?: Campaign }) {
  const t = useTranslations("admin.campaigns");
  const tu = useTranslations("admin.users");
  const router = useRouter();
  const can = useCan();
  const save = useAction(saveCampaign);
  const audience = useAction(campaignAudience);
  const act = useAction(campaignAction);

  const editable = can("campaigns.edit") && (!campaign || campaign.status === "draft");
  const [locale, setLocale] = useState<Locale>("fr");
  const [title, setTitle] = useState<Record<string, string>>(campaign?.title ?? {});
  const [body, setBody] = useState<Record<string, string>>(campaign?.body ?? {});
  const [deeplink, setDeeplink] = useState(campaign?.deeplink ?? "");
  const [segment, setSegment] = useState<Segment>({ ...EMPTY_SEGMENT, ...campaign?.segment });
  const [scheduledAt, setScheduledAt] = useState(toLocalInput(campaign?.scheduled_at));
  const [count, setCount] = useState<number | null>(campaign?.audience_count ?? null);

  const runAudience = audience.run;
  const segmentKey = JSON.stringify(segment);
  useEffect(() => {
    if (!editable) return;
    const timer = window.setTimeout(async () => {
      const r = await runAudience({ segment: JSON.parse(segmentKey) as Segment });
      if (r.ok && "data" in r) setCount(r.data.count);
    }, 400);
    return () => window.clearTimeout(timer);
  }, [segmentKey, editable, runAudience]);

  const valid = Boolean(title.fr?.trim() && body.fr?.trim());
  const patchSegment = (change: Partial<Segment>) => setSegment((s) => ({ ...s, ...change }));

  async function submit() {
    const clean = (rec: Record<string, string>) => Object.fromEntries(Object.entries(rec).filter(([, v]) => v.trim()));
    const result = await save.run(
      {
        ...(campaign ? { id: campaign.id } : {}),
        title: clean(title),
        body: clean(body),
        deeplink: deeplink.trim() || null,
        segment,
        scheduled_at: fromLocalInput(scheduledAt),
      },
      { success: t("saved") },
    );
    if (result.ok && "data" in result && !campaign) router.push(`/campaigns/${result.data.id}`);
  }

  const doAction = (action: "schedule" | "cancel" | "send_test") =>
    act.run({ id: campaign?.id ?? "", action }, { success: t(`done_${action}`) }).then((r) => r.ok);

  return (
    <div className="g-21 grid">
      <div className="stack">
        <section className="card">
          <div className="ch">
            <h3>{t("message")}</h3>
          </div>
          <div className="tabs" role="tablist" aria-label={t("languages")}>
            {LOCALES.map((l) => (
              <button
                key={l}
                type="button"
                role="tab"
                aria-selected={locale === l}
                className={locale === l ? "on" : undefined}
                onClick={() => setLocale(l)}
              >
                {l.toUpperCase()}
                {title[l]?.trim() ? "" : " ·"}
              </button>
            ))}
          </div>
          <p className="faint small mt1">{t("languages_hint")}</p>
          <div className="f mt">
            <label htmlFor="c-title">{t("field_title", { locale: locale.toUpperCase() })}</label>
            <input
              id="c-title"
              dir={direction(locale)}
              maxLength={65}
              disabled={!editable}
              value={title[locale] ?? ""}
              onChange={(e) => setTitle((v) => ({ ...v, [locale]: e.target.value }))}
            />
          </div>
          <div className="f">
            <label htmlFor="c-body">{t("field_body", { locale: locale.toUpperCase() })}</label>
            <textarea
              id="c-body"
              dir={direction(locale)}
              rows={3}
              maxLength={240}
              disabled={!editable}
              value={body[locale] ?? ""}
              onChange={(e) => setBody((v) => ({ ...v, [locale]: e.target.value }))}
            />
          </div>
          <div className="f">
            <label htmlFor="c-deeplink">{t("field_deeplink")}</label>
            <input
              id="c-deeplink"
              placeholder="omeo://..."
              maxLength={200}
              disabled={!editable}
              value={deeplink}
              onChange={(e) => setDeeplink(e.target.value)}
            />
          </div>
        </section>

        <section className="card">
          <div className="ch">
            <h3>{t("segment")}</h3>
            <span className="r small">{count === null ? "—" : t("audience", { count: formatNumber(count) })}</span>
          </div>
          <p className="faint small">{t("segment_hint")}</p>
          <div className="stack mt1">
            <Choices
              legend={t("seg_tiers")}
              values={TIERS}
              selected={segment.tiers}
              label={(v) => tu(`tier_${v}`)}
              onChange={(tiers) => patchSegment({ tiers })}
              disabled={!editable}
            />
            <Choices
              legend={t("seg_locales")}
              values={LOCALES}
              selected={segment.locales}
              label={(v) => v.toUpperCase()}
              onChange={(locales) => patchSegment({ locales })}
              disabled={!editable}
            />
            <Choices
              legend={t("seg_countries")}
              values={COUNTRIES}
              selected={segment.countries as (typeof COUNTRIES)[number][] | undefined}
              label={(v) => v}
              onChange={(countries) => patchSegment({ countries })}
              disabled={!editable}
            />
            <Choices
              legend={t("seg_goals")}
              values={GOALS}
              selected={segment.goals}
              label={(v) => tu(`goal_${v}`)}
              onChange={(goals) => patchSegment({ goals })}
              disabled={!editable}
            />
            <div className="f">
              <label htmlFor="c-inactive">{t("seg_inactive")}</label>
              <input
                id="c-inactive"
                type="number"
                min={1}
                max={365}
                placeholder="—"
                disabled={!editable}
                value={segment.inactive_days_min ?? ""}
                onChange={(e) =>
                  patchSegment({
                    inactive_days_min: e.target.value ? Math.max(1, Math.round(Number(e.target.value))) : null,
                  })
                }
              />
            </div>
          </div>
        </section>
      </div>

      <div className="stack">
        <section className="card">
          <div className="ch">
            <h3>{t("sending")}</h3>
          </div>
          <div className="f">
            <label htmlFor="c-when">{t("field_scheduled")}</label>
            <input
              id="c-when"
              type="datetime-local"
              disabled={!editable}
              value={scheduledAt}
              onChange={(e) => setScheduledAt(e.target.value)}
            />
          </div>
          {editable ? (
            <button type="button" className="btn primary" disabled={!valid || save.busy} onClick={() => void submit()}>
              <Icon name="check" />
              {campaign ? t("save") : t("create")}
            </button>
          ) : null}
          {campaign && can("campaigns.edit") && campaign.status === "draft" ? (
            <button
              type="button"
              className="btn ghost mt1"
              disabled={act.busy}
              onClick={() => void doAction("send_test")}
            >
              <Icon name="send" />
              {t("action_send_test")}
            </button>
          ) : null}
          {campaign && can("campaigns.schedule") && campaign.status === "draft" ? (
            <ConfirmDialog
              trigger={
                <button type="button" className="btn ghost mt1" disabled={!campaign.scheduled_at}>
                  <Icon name="calendar" />
                  {t("action_schedule")}
                </button>
              }
              title={t("action_schedule")}
              description={t("schedule_body", { count: formatNumber(count ?? campaign.audience_count ?? 0) })}
              confirmLabel={t("action_schedule")}
              onConfirm={() => doAction("schedule")}
            />
          ) : null}
          {campaign && can("campaigns.schedule") && campaign.status === "scheduled" ? (
            <ConfirmDialog
              trigger={
                <button type="button" className="btn danger mt1">
                  <Icon name="ban" />
                  {t("action_cancel")}
                </button>
              }
              title={t("action_cancel")}
              description={t("cancel_body")}
              confirmLabel={t("action_cancel")}
              danger
              onConfirm={() => doAction("cancel")}
            />
          ) : null}
          {campaign && campaign.status === "draft" && !campaign.scheduled_at ? (
            <p className="faint small mt1">{t("schedule_needs_date")}</p>
          ) : null}
        </section>

        <section className="card" aria-label={t("preview")}>
          <div className="ch">
            <h3>{t("preview")}</h3>
          </div>
          <div className="note info" dir={direction(locale)}>
            <span>
              <b>{title[locale] || title.fr || t("field_title", { locale: "" })}</b>
              <br />
              {body[locale] || body.fr || "…"}
            </span>
          </div>
        </section>
      </div>
    </div>
  );
}

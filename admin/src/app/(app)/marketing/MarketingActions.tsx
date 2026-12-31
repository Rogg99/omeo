"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { MediaField } from "@/components/content/media";
import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { useAction } from "@/hooks/use-action";

import type { components } from "@/lib/api/schema";

import { freezeCountry, liftFreeze, resolveDecision, updateMoment } from "./actions";

type Moment = components["schemas"]["MarketingMoment"];
type Deeplink = components["schemas"]["AppDeeplink"];

const DEEPLINKS: readonly Deeplink[] = [
  "omeo://plus",
  "omeo://subscription",
  "omeo://home",
  "omeo://journal",
  "omeo://meals/camera",
  "omeo://meals/catalog",
  "omeo://progress",
  "omeo://progress/weight",
  "omeo://programs",
  "omeo://challenges",
  "omeo://recipes",
  "omeo://training",
  "omeo://sport",
  "omeo://rewards",
  "omeo://referral",
  "omeo://weekly-card",
  "omeo://year-review",
  "omeo://help",
  "omeo://blog",
  "omeo://profile",
];

/** Promotion d'un temps fort : code, public, écran ouvert, affiche (téléversée directement vers le stockage). */
export function MomentPromoEditor({ moment }: { moment: Moment }) {
  const t = useTranslations("admin.marketing");
  const action = useAction(updateMoment);
  const [code, setCode] = useState(moment.promo_code ?? "");
  const [audience, setAudience] = useState(moment.audience);
  const [deeplink, setDeeplink] = useState<Deeplink>((moment.deeplink as Deeplink) || "");
  const [poster, setPoster] = useState<string | null | undefined>(undefined);
  const base = `moment-${moment.id}`;
  return (
    <details className="stack" style={{ width: "100%" }}>
      <summary className="small">
        {t("promo_edit")}
        {moment.promo_code ? <> · {t("promo_tag", { code: moment.promo_code })}</> : null}
      </summary>
      <form
        className="stack"
        onSubmit={(e) => {
          e.preventDefault();
          void action.run(
            {
              id: moment.id,
              promo_code: code.trim() || null,
              audience,
              deeplink,
              ...(poster === undefined ? {} : { poster_upload_id: poster }),
            },
            { success: t("done") },
          );
        }}
      >
        <div className="g3 grid">
          <div className="f">
            <label htmlFor={`${base}-code`}>{t("promo_code")}</label>
            <input
              id={`${base}-code`}
              value={code}
              maxLength={40}
              aria-describedby={`${base}-code-help`}
              onChange={(e) => setCode(e.target.value.toUpperCase())}
            />
            <span id={`${base}-code-help`} className="faint small">
              {t("promo_code_help")}
            </span>
          </div>
          <div className="f">
            <label htmlFor={`${base}-aud`}>{t("audience")}</label>
            <select
              id={`${base}-aud`}
              value={audience}
              onChange={(e) => setAudience(e.target.value as Moment["audience"])}
            >
              <option value="all">{t("audience_all")}</option>
              <option value="free">{t("audience_free")}</option>
            </select>
          </div>
          <div className="f">
            <label htmlFor={`${base}-link`}>{t("deeplink")}</label>
            <select id={`${base}-link`} value={deeplink} onChange={(e) => setDeeplink(e.target.value as Deeplink)}>
              <option value="">{t("deeplink_none")}</option>
              {DEEPLINKS.map((link) => (
                <option key={link} value={link}>
                  {link.replace("omeo://", "/")}
                </option>
              ))}
            </select>
          </div>
        </div>
        {moment.poster_url && poster === undefined ? <span className="faint small">{t("poster_current")}</span> : null}
        <MediaField label={t("poster")} media="image" value={poster ?? null} onChange={(v) => setPoster(v as string)} />
        <div>
          <button type="submit" className="btn" disabled={action.busy}>
            {t("save")}
          </button>
        </div>
      </form>
    </details>
  );
}

export function DecisionButtons({ id }: { id: string }) {
  const t = useTranslations("admin.marketing");
  const action = useAction(resolveDecision);
  return (
    <div className="r">
      <button
        type="button"
        className="btn"
        disabled={action.busy}
        onClick={() => action.run({ id, decision: "approve" }, { success: t("done") })}
      >
        {t("approve")}
      </button>
      <button
        type="button"
        className="btn ghost"
        disabled={action.busy}
        onClick={() => action.run({ id, decision: "refuse" }, { success: t("done") })}
      >
        {t("refuse")}
      </button>
    </div>
  );
}

export function MomentToggle({ id, suspended }: { id: string; suspended: boolean }) {
  const t = useTranslations("admin.marketing");
  const action = useAction(updateMoment);
  return (
    <button
      type="button"
      className="btn ghost"
      disabled={action.busy}
      onClick={() => action.run({ id, status: suspended ? "planned" : "suspended" }, { success: t("done") })}
    >
      {suspended ? t("resume") : t("suspend")}
    </button>
  );
}

export function LiftFreezeButton({ country }: { country: string }) {
  const t = useTranslations("admin.marketing");
  const action = useAction(liftFreeze);
  return (
    <button
      type="button"
      className="btn ghost"
      disabled={action.busy}
      onClick={() => action.run({ country }, { success: t("done") })}
    >
      {t("lift")}
    </button>
  );
}

/** Gel d'un pays : confirmé avec motif, car il coupe toutes les communications marketing du pays. */
export function FreezeForm() {
  const t = useTranslations("admin.marketing");
  const action = useAction(freezeCountry);
  const [country, setCountry] = useState("");
  const valid = /^[A-Za-z]{2}$/.test(country);
  return (
    <ConfirmDialog
      trigger={
        <button type="button" className="btn ghost">
          {t("freeze")}
        </button>
      }
      title={t("freeze")}
      description={t("freeze_body")}
      confirmLabel={t("freeze")}
      requireReason
      canConfirm={valid}
      onConfirm={async (reason) => (await action.run({ country, reason }, { success: t("done") })).ok}
    >
      <div className="f">
        <label htmlFor="freeze-country">{t("country")}</label>
        <input
          id="freeze-country"
          maxLength={2}
          placeholder="CM"
          value={country}
          onChange={(e) => setCountry(e.target.value.toUpperCase())}
        />
      </div>
    </ConfirmDialog>
  );
}

"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { useAction } from "@/hooks/use-action";
import {
  AI_MODEL_SETTINGS,
  type AIModelCategory,
  suggestionAIModel,
  suggestionAIModelCheckedAt,
} from "@/lib/ai-models";
import type { components } from "@/lib/api/schema";

import { updateSettings } from "./actions";

type Settings = components["schemas"]["Settings"];
type Json = string | number | boolean | null | Json[] | { [key: string]: Json };
type Obj = { [key: string]: Json };

const SECTIONS = [
  "nutrition",
  "ai",
  "app",
  "trial",
  "referral",
  "challenges",
  "notifications",
  "billing",
  "four_eyes",
] as const;
/** Champs texte longs. */
const LONG = new Set(["ai.system_prompt"]);

const isObj = (v: unknown): v is Obj => typeof v === "object" && v !== null && !Array.isArray(v);

/** Un champ numérique vidé vaut NaN : on bloque l'envoi tant qu'il en reste un. */
function hasNaN(v: Json | undefined): boolean {
  if (typeof v === "number") return Number.isNaN(v);
  if (Array.isArray(v)) return v.some(hasNaN);
  if (isObj(v)) return Object.values(v).some(hasNaN);
  return false;
}

/** `undefined` retire la clé (secret laissé inchangé). */
function setIn(obj: Obj, path: string[], value: Json | undefined): Obj {
  const [head, ...rest] = path;
  if (head === undefined) return obj;
  const child = obj[head];
  if (!rest.length && value === undefined) {
    const { [head]: _removed, ...others } = obj;
    return others;
  }
  return { ...obj, [head]: rest.length ? setIn(isObj(child) ? child : {}, rest, value) : (value as Json) };
}

/** Un champ, selon le type de la valeur actuelle (nombre, texte, booléen, liste de textes). */
function Leaf({
  path,
  value,
  onChange,
  disabled,
}: {
  path: string[];
  value: Json;
  onChange: (v: Json) => void;
  disabled: boolean;
}) {
  const t = useTranslations("admin.settings");
  const key = path.join(".");
  const id = `s-${path.join("-")}`;
  const msg = `f.${path.join("__")}`;
  const label = t.has(msg) ? t(msg) : path[path.length - 1];

  if (typeof value === "boolean") {
    return (
      <label className="row small" htmlFor={id}>
        <input
          id={id}
          type="checkbox"
          disabled={disabled}
          checked={value}
          onChange={(e) => onChange(e.target.checked)}
        />
        {label}
      </label>
    );
  }
  if (Array.isArray(value)) {
    return (
      <div className="f">
        <label htmlFor={id}>{label}</label>
        <input
          id={id}
          disabled={disabled}
          value={value.join(", ")}
          onChange={(e) =>
            onChange(
              e.target.value
                .split(",")
                .map((s) => s.trim())
                .filter(Boolean),
            )
          }
        />
        <span className="hint">{t("list_hint")}</span>
      </div>
    );
  }
  if (typeof value === "number") {
    return (
      <div className="f">
        <label htmlFor={id}>{label}</label>
        <input
          id={id}
          type="number"
          step="any"
          disabled={disabled}
          value={Number.isFinite(value) ? value : ""}
          onChange={(e) => onChange(e.target.value === "" ? Number.NaN : Number(e.target.value))}
        />
      </div>
    );
  }
  const category = AI_MODEL_SETTINGS[key];
  if (category) {
    return (
      <ModelPicker
        id={id}
        label={label ?? key}
        category={category}
        value={String(value ?? "")}
        onChange={onChange}
        disabled={disabled}
      />
    );
  }
  return (
    <div className="f">
      <label htmlFor={id}>{label}</label>
      {LONG.has(key) ? (
        <textarea
          id={id}
          rows={5}
          disabled={disabled}
          value={String(value ?? "")}
          onChange={(e) => onChange(e.target.value)}
        />
      ) : (
        <input id={id} disabled={disabled} value={String(value ?? "")} onChange={(e) => onChange(e.target.value)} />
      )}
    </div>
  );
}

const CUSTOM = "__custom__";
const usd = (n: number) => `${n.toFixed(2)} $`;

/** Choix d'un modèle IA parmi les suggestions de sa catégorie, ou saisie libre d'un identifiant OpenRouter. */
function ModelPicker({
  id,
  label,
  category,
  value,
  onChange,
  disabled,
}: {
  id: string;
  label: string;
  category: AIModelCategory;
  value: string;
  onChange: (v: Json) => void;
  disabled: boolean;
}) {
  const t = useTranslations("admin.settings");
  const options = suggestionAIModel[category];
  const known = options.find((m) => m.id === value);
  const [custom, setCustom] = useState(value !== "" && !known);

  return (
    <div className="f">
      <label htmlFor={id}>{label}</label>
      <select
        id={id}
        disabled={disabled}
        value={custom ? CUSTOM : value}
        onChange={(e) => {
          const v = e.target.value;
          setCustom(v === CUSTOM);
          if (v !== CUSTOM) onChange(v);
        }}
      >
        <option value="">{t("model_default")}</option>
        {options.map((m, i) => (
          <option key={m.id} value={m.id}>
            {`${m.label} · ${usd(m.inputUsdPerM)} / ${usd(m.outputUsdPerM)}${i === 0 ? ` · ${t("model_recommended")}` : ""}`}
          </option>
        ))}
        <option value={CUSTOM}>{t("model_custom")}</option>
      </select>
      {custom ? (
        <input
          aria-label={t("model_custom_id")}
          placeholder="fournisseur/modele"
          disabled={disabled}
          value={value}
          onChange={(e) => onChange(e.target.value.trim())}
        />
      ) : null}
      <span className="hint">
        {known ? `${known.note} ` : ""}
        {t("model_price_hint", { date: suggestionAIModelCheckedAt })}
      </span>
    </div>
  );
}

/** Secrets (clés d'API) : jamais relus. Champ vide = inchangé, null = effacé à l'enregistrement. */
const SECRETS = ["openrouter_api_key", "unsplash_access_key"] as const;

function SecretField({
  id,
  label,
  isSet,
  hint,
  draft,
  onChange,
  disabled,
}: {
  id: string;
  label: string;
  isSet: boolean;
  hint: string | null;
  draft: Json | undefined;
  onChange: (v: Json | undefined) => void;
  disabled: boolean;
}) {
  const t = useTranslations("admin.settings");
  const cleared = draft === null;
  const status = cleared ? t("secret_will_clear") : isSet ? t("secret_set", { hint: hint ?? "" }) : t("secret_unset");
  return (
    <div className="f">
      <label htmlFor={id}>{label}</label>
      <div className="row">
        <input
          id={id}
          className="grow"
          type="password"
          autoComplete="off"
          spellCheck={false}
          placeholder={isSet ? t("secret_replace") : t("secret_enter")}
          disabled={disabled}
          value={typeof draft === "string" ? draft : ""}
          onChange={(e) => onChange(e.target.value.trim() || undefined)}
        />
        {isSet && !disabled ? (
          <button type="button" className="btn ghost" onClick={() => onChange(cleared ? undefined : null)}>
            {cleared ? t("secret_keep") : t("secret_clear")}
          </button>
        ) : null}
      </div>
      <span className="hint">{status}</span>
    </div>
  );
}

function Fields({
  path,
  value,
  onChange,
  disabled,
}: {
  path: string[];
  value: Obj;
  onChange: (path: string[], v: Json | undefined) => void;
  disabled: boolean;
}) {
  const t = useTranslations("admin.settings");
  return (
    <>
      {Object.entries(value).map(([k, v]) => {
        const p = [...path, k];
        const secret = SECRETS.find((name) => k === name || k === `${name}_hint`);
        if (secret) return null;
        const secretOf = SECRETS.find((name) => k === `${name}_set`);
        if (secretOf) {
          const sp = [...path, secretOf];
          return (
            <SecretField
              key={k}
              id={`s-${sp.join("-")}`}
              label={t.has(`f.${sp.join("__")}`) ? t(`f.${sp.join("__")}`) : secretOf}
              isSet={v === true}
              hint={typeof value[`${secretOf}_hint`] === "string" ? String(value[`${secretOf}_hint`]) : null}
              draft={value[secretOf]}
              onChange={(nv) => onChange(sp, nv)}
              disabled={disabled}
            />
          );
        }
        if (isObj(v)) {
          const msg = `f.${p.join("__")}`;
          return (
            <fieldset key={k} className="f">
              <legend>{t.has(msg) ? t(msg) : k}</legend>
              <div className="g2 grid">
                <Fields path={p} value={v} onChange={onChange} disabled={disabled} />
              </div>
            </fieldset>
          );
        }
        return <Leaf key={k} path={p} value={v} onChange={(nv) => onChange(p, nv)} disabled={disabled} />;
      })}
    </>
  );
}

export function SettingsEditor({ settings, canEdit }: { settings: Settings; canEdit: boolean }) {
  const t = useTranslations("admin.settings");
  const { run, busy } = useAction(updateSettings);
  const initial = settings as unknown as Obj;
  const [draft, setDraft] = useState<Obj>(initial);

  const changed = SECTIONS.filter((s) => JSON.stringify(draft[s]) !== JSON.stringify(initial[s]));
  const hasInvalid = changed.some((s) => hasNaN(draft[s]));

  return (
    <div className="stack">
      {canEdit ? (
        <div className="card row" style={{ position: "sticky", top: 8, zIndex: 2 }}>
          <span className="small grow">
            {changed.length
              ? t("changed", { sections: changed.map((s) => t(`section_${s}`)).join(", ") })
              : t("no_change")}
          </span>
          <button
            type="button"
            className="btn ghost"
            disabled={!changed.length || busy}
            onClick={() => setDraft(initial)}
          >
            {t("reset")}
          </button>
          <ConfirmDialog
            trigger={
              <button type="button" className="btn primary" disabled={!changed.length || busy || hasInvalid}>
                {t("save")}
              </button>
            }
            title={t("save")}
            description={changed.includes("nutrition") ? t("save_body_nutrition") : t("save_body")}
            confirmLabel={t("save")}
            requireReason
            onConfirm={async (reason) => {
              const body = Object.fromEntries(changed.map((s) => [s, draft[s]]));
              return (await run({ reason, ...body }, { success: t("saved") })).ok;
            }}
          />
        </div>
      ) : null}
      {SECTIONS.filter((s) => isObj(draft[s])).map((s) => (
        <section key={s} className="card">
          <div className="ch">
            <h3>{t(`section_${s}`)}</h3>
          </div>
          {t.has(`hint_${s}`) ? <p className="faint small">{t(`hint_${s}`)}</p> : null}
          <div className="g2 grid">
            <Fields
              path={[s]}
              value={draft[s] as Obj}
              onChange={(path, v) => setDraft((d) => setIn(d, path, v))}
              disabled={!canEdit}
            />
          </div>
        </section>
      ))}
    </div>
  );
}

"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { Icon } from "@/components/icons/Icon";
import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { Tag } from "@/components/ui/Tags";
import { useAction } from "@/hooks/use-action";
import type { components } from "@/lib/api/schema";

import { updateIntegration } from "./actions";

type Integration = components["schemas"]["Integration"];

export function ProvidersEditor({ providers, canEdit }: { providers: Integration[]; canEdit: boolean }) {
  const t = useTranslations("admin.providers");
  return (
    <>
      {(["payment", "ai"] as const).map((kind) => (
        <section key={kind} className="card" style={{ marginBottom: 16 }}>
          <div className="ch">
            <h3>{t(`kind_${kind}`)}</h3>
          </div>
          <p className="faint small">{t(`hint_${kind}`)}</p>
          <div className="tbl-scroll">
            <table>
              <caption className="sr-only">{t(`kind_${kind}`)}</caption>
              <thead>
                <tr>
                  <th>{t("col_provider")}</th>
                  <th>{t("col_status")}</th>
                  {kind === "ai" ? <th>{t("col_priority")}</th> : null}
                  <th>{t("col_secrets")}</th>
                  {canEdit ? (
                    <th>
                      <span className="sr-only">{t("edit")}</span>
                    </th>
                  ) : null}
                </tr>
              </thead>
              <tbody>
                {providers
                  .filter((p) => p.kind === kind)
                  .sort((a, b) => a.priority - b.priority)
                  .map((p) => (
                    <tr key={p.code}>
                      <td>
                        <b>{p.label}</b>
                        {kind === "ai" && p.config.vision_model ? (
                          <div className="faint small">{p.config.vision_model}</div>
                        ) : null}
                      </td>
                      <td>
                        <span className="r">
                          {p.enabled ? <Tag tone="green">{t("enabled")}</Tag> : <Tag>{t("disabled")}</Tag>}
                          {p.configured ? null : <Tag tone="orange">{t("incomplete")}</Tag>}
                        </span>
                      </td>
                      {kind === "ai" ? <td className="num">{p.priority}</td> : null}
                      <td className="small">
                        {Object.entries(p.secrets)
                          .map(
                            ([name, s]) =>
                              `${t.has(`f_${name}`) ? t(`f_${name}`) : name} : ${s.set ? `••••${s.last4 ?? ""}` : "—"}`,
                          )
                          .join(" · ")}
                      </td>
                      {canEdit ? (
                        <td>
                          <ProviderEdit provider={p} />
                        </td>
                      ) : null}
                    </tr>
                  ))}
              </tbody>
            </table>
          </div>
        </section>
      ))}
    </>
  );
}

function ProviderEdit({ provider }: { provider: Integration }) {
  const t = useTranslations("admin.providers");
  const { run } = useAction(updateIntegration);
  const [enabled, setEnabled] = useState(provider.enabled);
  const [priority, setPriority] = useState(String(provider.priority));
  const [config, setConfig] = useState<Record<string, string>>(
    Object.fromEntries(Object.entries(provider.config).map(([k, v]) => [k, v ?? ""])),
  );
  // Secrets : vides = inchangés (on n'affiche jamais la valeur enregistrée)
  const [secrets, setSecrets] = useState<Record<string, string>>({});
  const [reason, setReason] = useState("");
  const label = (name: string) => (t.has(`f_${name}`) ? t(`f_${name}`) : name);
  const valid = reason.trim().length >= 3;

  return (
    <ConfirmDialog
      trigger={
        <button type="button" className="btn sm ghost">
          <Icon name="edit" />
          {t("edit")}
        </button>
      }
      title={t("edit_title", { name: provider.label })}
      description={t("edit_hint")}
      confirmLabel={t("submit")}
      canConfirm={valid}
      onConfirm={async () => {
        const changedSecrets = Object.fromEntries(Object.entries(secrets).filter(([, v]) => v.trim() !== ""));
        const result = await run(
          {
            kind: provider.kind,
            code: provider.code,
            enabled,
            ...(provider.kind === "ai" ? { priority: Number(priority) } : {}),
            config,
            ...(Object.keys(changedSecrets).length ? { secrets: changedSecrets } : {}),
            reason,
          },
          { success: t("saved") },
        );
        return result.ok;
      }}
    >
      <label className="row">
        <input type="checkbox" checked={enabled} onChange={(e) => setEnabled(e.target.checked)} />
        {t("enabled")}
      </label>
      {provider.kind === "ai" ? (
        <div className="f">
          <label htmlFor={`prio-${provider.code}`}>{t("col_priority")}</label>
          <input
            id={`prio-${provider.code}`}
            type="number"
            min={1}
            max={1000}
            value={priority}
            onChange={(e) => setPriority(e.target.value)}
          />
        </div>
      ) : null}
      {Object.keys(provider.config).map((name) => (
        <div className="f" key={name}>
          <label htmlFor={`cfg-${provider.code}-${name}`}>
            {label(name)}
            {provider.required.config?.includes(name) ? " *" : ""}
          </label>
          <input
            id={`cfg-${provider.code}-${name}`}
            value={config[name] ?? ""}
            onChange={(e) => setConfig((c) => ({ ...c, [name]: e.target.value }))}
          />
        </div>
      ))}
      {Object.entries(provider.secrets).map(([name, current]) => (
        <div className="f" key={name}>
          <label htmlFor={`sec-${provider.code}-${name}`}>
            {label(name)}
            {provider.required.secrets?.includes(name) ? " *" : ""}
          </label>
          <input
            id={`sec-${provider.code}-${name}`}
            type="password"
            autoComplete="off"
            placeholder={current.set ? t("secret_keep", { last4: current.last4 ?? "" }) : ""}
            value={secrets[name] ?? ""}
            onChange={(e) => setSecrets((s) => ({ ...s, [name]: e.target.value }))}
          />
        </div>
      ))}
      <div className="f">
        <label htmlFor={`reason-${provider.code}`}>{t("reason")}</label>
        <input
          id={`reason-${provider.code}`}
          value={reason}
          onChange={(e) => setReason(e.target.value)}
          aria-invalid={!valid}
        />
      </div>
    </ConfirmDialog>
  );
}

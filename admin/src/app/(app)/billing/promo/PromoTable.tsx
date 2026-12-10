"use client";

import { useTranslations } from "next-intl";
import { useMemo, useState } from "react";

import { Icon } from "@/components/icons/Icon";
import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { DataTable, type Column } from "@/components/ui/DataTable";
import { Tag } from "@/components/ui/Tags";
import { useAction } from "@/hooks/use-action";
import type { components } from "@/lib/api/schema";
import { formatDate } from "@/lib/format";

import { savePromo } from "../actions";

type Promo = components["schemas"]["PromoCode"];
const KINDS = ["percent", "amount", "free_days"] as const satisfies readonly Promo["kind"][];

export function PromoTable({
  rows,
  total,
  page,
  pageSize,
  planCodes,
  canManage,
}: {
  rows: Promo[];
  total: number;
  page: number;
  pageSize: number;
  planCodes: string[];
  canManage: boolean;
}) {
  const t = useTranslations("admin.billing");
  const tc = useTranslations("admin.common");
  const columns = useMemo<Column<Promo>[]>(
    () => [
      { id: "code", header: t("col_code"), cell: ({ row }) => <b className="mono">{row.original.code}</b> },
      {
        id: "value",
        header: t("col_value"),
        cell: ({ row }) => t(`promo_value_${row.original.kind}`, { value: row.original.value }),
      },
      { id: "plans", header: t("col_plans"), cell: ({ row }) => row.original.plan_codes?.join(", ") || t("all_plans") },
      {
        id: "usage",
        header: t("col_usage"),
        cell: ({ row }) => (
          <span className="num">
            {row.original.redeemed_count ?? 0} / {row.original.max_redemptions ?? "∞"}
          </span>
        ),
      },
      {
        id: "validity",
        header: t("col_validity"),
        cell: ({ row }) =>
          `${formatDate(row.original.valid_from)} → ${row.original.valid_until ? formatDate(row.original.valid_until) : "∞"}`,
      },
      {
        id: "status",
        header: t("col_status"),
        cell: ({ row }) =>
          row.original.active === false ? <Tag>{t("inactive")}</Tag> : <Tag tone="green">{t("active")}</Tag>,
      },
      ...(canManage
        ? [
            {
              id: "edit",
              header: tc("actions"),
              cell: ({ row }: { row: { original: Promo } }) => (
                <PromoDialog promo={row.original} planCodes={planCodes} />
              ),
            },
          ]
        : []),
    ],
    [t, tc, canManage, planCodes],
  );
  return (
    <DataTable
      caption={t("promo_title")}
      columns={columns}
      data={rows}
      total={total}
      page={page}
      pageSize={pageSize}
      rowKey={(r) => r.id ?? r.code}
      empty={t("empty_promo")}
    />
  );
}

/** Création (sans `promo`) ou modification d'un code. */
export function PromoDialog({ promo, planCodes }: { promo?: Promo; planCodes: string[] }) {
  const t = useTranslations("admin.billing");
  const { run } = useAction(savePromo);
  const [code, setCode] = useState(promo?.code ?? "");
  const [kind, setKind] = useState<Promo["kind"]>(promo?.kind ?? "percent");
  const [value, setValue] = useState(String(promo?.value ?? 20));
  const [plans, setPlans] = useState<string[]>(promo?.plan_codes ?? []);
  const [max, setMax] = useState(promo?.max_redemptions ? String(promo.max_redemptions) : "");
  const [from, setFrom] = useState(promo?.valid_from?.slice(0, 10) ?? new Date().toISOString().slice(0, 10));
  const [until, setUntil] = useState(promo?.valid_until?.slice(0, 10) ?? "");
  const [active, setActive] = useState(promo?.active !== false);

  const n = Math.round(Number(value));
  const valid =
    /^[A-Za-z0-9_-]{3,32}$/.test(code.trim()) &&
    n >= 1 &&
    (kind !== "percent" || n <= 100) &&
    Boolean(from) &&
    (!until || until >= from);
  const id = promo?.id ?? "new";

  return (
    <ConfirmDialog
      trigger={
        promo ? (
          <button type="button" className="btn sm ghost">
            <Icon name="edit" />
            {t("edit")}
          </button>
        ) : (
          <button type="button" className="btn primary">
            <Icon name="plus" />
            {t("promo_new")}
          </button>
        )
      }
      title={promo ? t("promo_edit_title", { code: promo.code }) : t("promo_new")}
      confirmLabel={promo ? t("submit") : t("promo_create")}
      canConfirm={valid}
      onConfirm={async () => {
        const result = await run(
          {
            ...(promo?.id ? { id: promo.id } : {}),
            code: code.trim(),
            kind,
            value: n,
            plan_codes: plans,
            max_redemptions: max ? Math.round(Number(max)) : null,
            valid_from: from,
            valid_until: until || null,
            active,
          },
          { success: t("saved") },
        );
        return result.ok;
      }}
    >
      <div className="f">
        <label htmlFor={`promo-code-${id}`}>{t("col_code")}</label>
        <input
          id={`promo-code-${id}`}
          value={code}
          maxLength={32}
          onChange={(e) => setCode(e.target.value.toUpperCase())}
        />
      </div>
      <div className="row">
        <div className="f">
          <label htmlFor={`promo-kind-${id}`}>{t("promo_kind")}</label>
          <select id={`promo-kind-${id}`} value={kind} onChange={(e) => setKind(e.target.value as Promo["kind"])}>
            {KINDS.map((k) => (
              <option key={k} value={k}>
                {t(`promo_kind_${k}`)}
              </option>
            ))}
          </select>
        </div>
        <div className="f">
          <label htmlFor={`promo-value-${id}`}>{t(`promo_unit_${kind}`)}</label>
          <input
            id={`promo-value-${id}`}
            type="number"
            min={1}
            max={kind === "percent" ? 100 : undefined}
            value={value}
            onChange={(e) => setValue(e.target.value)}
          />
        </div>
      </div>
      <fieldset className="f">
        <legend>{t("col_plans")}</legend>
        <div className="row">
          {planCodes.map((c) => (
            <label key={c} className="row">
              <input
                type="checkbox"
                checked={plans.includes(c)}
                onChange={(e) => setPlans((list) => (e.target.checked ? [...list, c] : list.filter((x) => x !== c)))}
              />
              {c}
            </label>
          ))}
        </div>
        <p className="faint small">{t("promo_plans_hint")}</p>
      </fieldset>
      <div className="row">
        <div className="f">
          <label htmlFor={`promo-from-${id}`}>{t("valid_from")}</label>
          <input id={`promo-from-${id}`} type="date" value={from} onChange={(e) => setFrom(e.target.value)} />
        </div>
        <div className="f">
          <label htmlFor={`promo-until-${id}`}>{t("valid_until")}</label>
          <input
            id={`promo-until-${id}`}
            type="date"
            value={until}
            min={from}
            onChange={(e) => setUntil(e.target.value)}
          />
        </div>
      </div>
      <div className="f">
        <label htmlFor={`promo-max-${id}`}>{t("max_redemptions")}</label>
        <input
          id={`promo-max-${id}`}
          type="number"
          min={1}
          placeholder="∞"
          value={max}
          onChange={(e) => setMax(e.target.value)}
        />
      </div>
      <label className="row">
        <input type="checkbox" checked={active} onChange={(e) => setActive(e.target.checked)} />
        {t("active")}
      </label>
    </ConfirmDialog>
  );
}

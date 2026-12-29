"use client";

import { useTranslations } from "next-intl";
import { useMemo } from "react";

import { DataTable, type Column } from "@/components/ui/DataTable";
import { SelectFilter } from "@/components/ui/Filters";
import { Tag } from "@/components/ui/Tags";
import { useCan } from "@/components/providers/StaffProvider";
import type { components } from "@/lib/api/schema";
import { formatDate, formatDateTime, formatNumber, formatRatio } from "@/lib/format";
import { useAction } from "@/hooks/use-action";

import { adAction, publicationAction } from "./actions";
import { ASSET_STATUSES, PUBLICATION_STATUSES, TRIGGERS } from "./constants";

type S = components["schemas"];
type Paging = { total: number; page: number; pageSize: number };

const usd = (cents: number | null) => (cents === null ? "—" : `${formatNumber(cents / 100, 2)} $`);

export function AssetsTable({ rows, ...paging }: { rows: S["MarketingAsset"][] } & Paging) {
  const t = useTranslations("admin.marketing");
  const tc = useTranslations("admin.common");
  const columns = useMemo<Column<S["MarketingAsset"]>[]>(
    () => [
      {
        id: "asset",
        header: t("col_asset"),
        cell: ({ row }) => (
          <div>
            <b>{row.original.texts.title ?? row.original.texts.headline ?? row.original.kind}</b>
            <div className="faint small">
              {[t(`kind_${row.original.kind}`), row.original.locale, row.original.country].filter(Boolean).join(" · ")}
            </div>
          </div>
        ),
      },
      {
        id: "status",
        header: t("col_status"),
        cell: ({ row }) => (
          <Tag tone={row.original.status === "approved" ? "green" : row.original.status === "rejected" ? "red" : ""}>
            {t(`asset_${row.original.status}`)}
          </Tag>
        ),
      },
      {
        id: "check",
        header: t("col_check"),
        cell: ({ row }) => {
          const problems = row.original.check_report.problems ?? [];
          return problems.length ? (
            <span className="small">{problems.join(", ")}</span>
          ) : (
            <Tag tone="green">{t("check_ok")}</Tag>
          );
        },
      },
      { id: "created", header: t("col_created"), cell: ({ row }) => formatDate(row.original.created_at) },
    ],
    [t],
  );
  return (
    <DataTable
      caption={t("tab_studio")}
      columns={columns}
      data={rows}
      {...paging}
      rowKey={(r) => r.id}
      empty={t("empty")}
      tools={
        <SelectFilter
          label={t("col_status")}
          param="status"
          allLabel={tc("all")}
          options={ASSET_STATUSES.map((v) => ({ value: v, label: t(`asset_${v}`) }))}
        />
      }
    />
  );
}

function PublicationButtons({ row }: { row: S["MarketingPublication"] }) {
  const t = useTranslations("admin.marketing");
  const action = useAction(publicationAction);
  if (row.status !== "scheduled" && row.status !== "failed") return null;
  return (
    <div className="r">
      <button
        type="button"
        className="btn ghost"
        disabled={action.busy}
        onClick={() => action.run({ id: row.id, action: "published" }, { success: t("done") })}
      >
        {t("mark_published")}
      </button>
      <button
        type="button"
        className="btn ghost"
        disabled={action.busy}
        onClick={() => action.run({ id: row.id, action: "cancel" }, { success: t("done") })}
      >
        {t("cancel")}
      </button>
    </div>
  );
}

export function PublicationsTable({ rows, ...paging }: { rows: S["MarketingPublication"][] } & Paging) {
  const t = useTranslations("admin.marketing");
  const tc = useTranslations("admin.common");
  const can = useCan();
  const manage = can("marketing.manage");
  const columns = useMemo<Column<S["MarketingPublication"]>[]>(
    () => [
      {
        id: "pub",
        header: t("col_publication"),
        cell: ({ row }) => (
          <div>
            <b>
              {t(`channel_${row.original.channel}`)} · {row.original.country} · {row.original.variant.toUpperCase()}
            </b>
            <div className="faint small">{row.original.caption}</div>
          </div>
        ),
      },
      { id: "when", header: t("col_scheduled"), cell: ({ row }) => formatDateTime(row.original.scheduled_at) },
      {
        id: "status",
        header: t("col_status"),
        cell: ({ row }) => (
          <Tag tone={row.original.status === "published" ? "green" : row.original.status === "failed" ? "red" : ""}>
            {t(`pub_${row.original.status}`)}
          </Tag>
        ),
      },
      {
        id: "perf",
        header: t("col_perf"),
        cell: ({ row }) => (
          <span className="num small">
            {t("perf_value", {
              impressions: formatNumber(row.original.impressions),
              clicks: formatNumber(row.original.clicks),
              signups: formatNumber(row.original.signups),
            })}
            <div className="faint">{formatRatio(row.original.ctr)}</div>
          </span>
        ),
      },
      ...(manage
        ? [
            { id: "actions", header: "", cell: ({ row }) => <PublicationButtons row={row.original} /> } as Column<
              S["MarketingPublication"]
            >,
          ]
        : []),
    ],
    [t, manage],
  );
  return (
    <DataTable
      caption={t("tab_publications")}
      columns={columns}
      data={rows}
      {...paging}
      rowKey={(r) => r.id}
      empty={t("empty")}
      tools={
        <SelectFilter
          label={t("col_status")}
          param="status"
          allLabel={tc("all")}
          options={PUBLICATION_STATUSES.map((v) => ({ value: v, label: t(`pub_${v}`) }))}
        />
      }
    />
  );
}

function AdButtons({ row }: { row: S["AdCampaign"] }) {
  const t = useTranslations("admin.marketing");
  const action = useAction(adAction);
  const run = (kind: "pause" | "resume" | "end") => action.run({ id: row.id, action: kind }, { success: t("done") });
  if (row.status === "ended") return null;
  return (
    <div className="r">
      {row.status === "active" ? (
        <button type="button" className="btn ghost" disabled={action.busy} onClick={() => run("pause")}>
          {t("pause")}
        </button>
      ) : (
        <button type="button" className="btn ghost" disabled={action.busy} onClick={() => run("resume")}>
          {t("resume")}
        </button>
      )}
      <button type="button" className="btn ghost" disabled={action.busy} onClick={() => run("end")}>
        {t("end")}
      </button>
    </div>
  );
}

export function AdsTable({ rows, ...paging }: { rows: S["AdCampaign"][] } & Paging) {
  const t = useTranslations("admin.marketing");
  const can = useCan();
  const manage = can("marketing.manage");
  const columns = useMemo<Column<S["AdCampaign"]>[]>(
    () => [
      {
        id: "name",
        header: t("col_campaign"),
        cell: ({ row }) => (
          <div>
            <b>{row.original.name}</b>
            <div className="faint small">
              {row.original.platform} · {row.original.country} · {formatDate(row.original.starts_on)} →{" "}
              {formatDate(row.original.ends_on)}
            </div>
          </div>
        ),
      },
      {
        id: "budget",
        header: t("col_budget"),
        cell: ({ row }) => (
          <span className="num small">
            {usd(row.original.spent_cents)} / {usd(row.original.total_budget_cents)}
            <div className="faint">{t("per_day", { amount: usd(row.original.daily_budget_cents) })}</div>
          </span>
        ),
      },
      {
        id: "results",
        header: t("col_results"),
        cell: ({ row }) => (
          <span className="num small">
            {t("ad_results", {
              installs: formatNumber(row.original.installs),
              subscribers: formatNumber(row.original.subscribers),
            })}
            <div className="faint">{t("cost_per_sub", { amount: usd(row.original.cost_per_subscriber_cents) })}</div>
          </span>
        ),
      },
      {
        id: "status",
        header: t("col_status"),
        cell: ({ row }) => (
          <div>
            <Tag tone={row.original.status === "active" ? "green" : row.original.status === "paused" ? "orange" : ""}>
              {t(`ad_${row.original.status}`)}
            </Tag>
            {row.original.paused_reason ? <div className="faint small">{row.original.paused_reason}</div> : null}
          </div>
        ),
      },
      ...(manage
        ? [
            { id: "actions", header: "", cell: ({ row }) => <AdButtons row={row.original} /> } as Column<
              S["AdCampaign"]
            >,
          ]
        : []),
    ],
    [t, manage],
  );
  return (
    <DataTable
      caption={t("tab_ads")}
      columns={columns}
      data={rows}
      {...paging}
      rowKey={(r) => r.id}
      empty={t("empty")}
    />
  );
}

export function RetentionTable({ rows, ...paging }: { rows: S["RetentionCaseRow"][] } & Paging) {
  const t = useTranslations("admin.marketing");
  const tc = useTranslations("admin.common");
  const columns = useMemo<Column<S["RetentionCaseRow"]>[]>(
    () => [
      { id: "created", header: t("col_created"), cell: ({ row }) => formatDateTime(row.original.created_at) },
      { id: "trigger", header: t("col_trigger"), cell: ({ row }) => t(`trigger_${row.original.trigger}`) },
      { id: "reason", header: t("col_reason"), cell: ({ row }) => row.original.reason },
      { id: "offer", header: t("col_offer"), cell: ({ row }) => t(`offer_${row.original.offer_kind}`) },
      {
        id: "status",
        header: t("col_status"),
        cell: ({ row }) => (
          <Tag tone={row.original.status === "accepted" ? "green" : row.original.status === "declined" ? "red" : ""}>
            {t(`case_${row.original.status}`)}
          </Tag>
        ),
      },
    ],
    [t],
  );
  return (
    <DataTable
      caption={t("tab_retention")}
      columns={columns}
      data={rows}
      {...paging}
      rowKey={(r) => r.id}
      empty={t("empty")}
      tools={
        <SelectFilter
          label={t("col_trigger")}
          param="trigger"
          allLabel={tc("all")}
          options={TRIGGERS.map((v) => ({ value: v, label: t(`trigger_${v}`) }))}
        />
      }
    />
  );
}

"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useMemo } from "react";

import { DataTable, type Column } from "@/components/ui/DataTable";
import { SearchFilter, SelectFilter } from "@/components/ui/Filters";
import { Tag } from "@/components/ui/Tags";
import type { components } from "@/lib/api/schema";
import { ANNOTATOR_STATUSES, ANNOTATOR_TIERS, COUNTRIES } from "@/lib/domain";
import { formatNumber } from "@/lib/format";

import { formatUsd, TierBadge, Trend } from "./parts";

type Row = components["schemas"]["AdminAnnotatorRow"];

export function AnnotatorsTable({
  rows,
  total,
  page,
  pageSize,
}: {
  rows: Row[];
  total: number;
  page: number;
  pageSize: number;
}) {
  const t = useTranslations("admin.annotation");
  const tc = useTranslations("admin.common");

  const columns = useMemo<Column<Row>[]>(
    () => [
      {
        id: "name",
        header: t("col_annotator"),
        cell: ({ row }) => (
          <div>
            <Link href={`/annotation/${row.original.id}`} className="row-link">
              {row.original.name}
            </Link>
            {row.original.is_validator ? <Tag tone="blue">{t("validator")}</Tag> : null}
            <div className="faint small">{row.original.email}</div>
          </div>
        ),
      },
      { id: "country", header: t("col_country"), cell: ({ row }) => row.original.country },
      { id: "tier", header: t("col_tier"), cell: ({ row }) => <TierBadge tier={row.original.tier} /> },
      {
        id: "score",
        header: t("col_score"),
        cell: ({ row }) => (
          <span className="num">
            {row.original.score_percent === null ? "—" : `${row.original.score_percent} %`}{" "}
            <Trend points={row.original.trend_points} />
          </span>
        ),
      },
      { id: "judged", header: t("col_judged"), cell: ({ row }) => formatNumber(row.original.judged_count) },
      {
        id: "week",
        header: t("col_week"),
        cell: ({ row }) => (
          <span className="num">
            {t("week_value", { reviews: row.original.week_reviews, correct: row.original.week_correct })}
            <div className="faint small">{formatUsd(row.original.week_earned_cents)}</div>
          </span>
        ),
      },
    ],
    [t],
  );

  return (
    <DataTable
      caption={t("title")}
      columns={columns}
      data={rows}
      total={total}
      page={page}
      pageSize={pageSize}
      rowKey={(r) => r.id}
      empty={t("empty")}
      tools={
        <>
          <SearchFilter label={t("search")} />
          <SelectFilter
            label={t("col_country")}
            param="country"
            allLabel={tc("all")}
            options={COUNTRIES.map((c) => ({ value: c, label: c }))}
          />
          <SelectFilter
            label={t("col_tier")}
            param="tier"
            allLabel={tc("all")}
            options={ANNOTATOR_TIERS.map((v) => ({ value: v, label: t(`tier_${v}`) }))}
          />
          <SelectFilter
            label={t("col_status")}
            param="status"
            allLabel={tc("all")}
            options={ANNOTATOR_STATUSES.map((v) => ({ value: v, label: t(`status_${v}`) }))}
          />
          <SelectFilter
            label={t("ordering")}
            param="ordering"
            allLabel={t("ordering_score")}
            options={(["volume", "recent"] as const).map((v) => ({ value: v, label: t(`ordering_${v}`) }))}
          />
        </>
      }
    />
  );
}

"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useMemo } from "react";

import { DataTable, type Column } from "@/components/ui/DataTable";
import { SegmentFilter, SelectFilter } from "@/components/ui/Filters";
import { Tag } from "@/components/ui/Tags";
import type { components } from "@/lib/api/schema";
import { FEEDBACK_REASONS, FEEDBACK_STATUSES } from "@/lib/domain";
import { formatRatio, formatRelative } from "@/lib/format";

type Row = components["schemas"]["AdminFeedbackRow"];

const STATUS_TONE = { new: "blue", handled: "green", ignored: "" } as const;

export function FeedbackStatusTag({ status }: { status: Row["status"] }) {
  const t = useTranslations("admin.feedback");
  return <Tag tone={STATUS_TONE[status]}>{t(`status_${status}`)}</Tag>;
}

export function FeedbackTable({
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
  const t = useTranslations("admin.feedback");
  const tc = useTranslations("admin.common");
  const columns = useMemo<Column<Row>[]>(
    () => [
      {
        id: "dish",
        header: t("col_dish"),
        cell: ({ row }) => (
          <div className="row">
            {row.original.thumbnail ? (
              // eslint-disable-next-line @next/next/no-img-element -- vignette servie par le CDN de l'API
              <img
                src={row.original.thumbnail.url}
                alt=""
                width={40}
                height={40}
                style={{ borderRadius: 8, objectFit: "cover" }}
              />
            ) : null}
            <Link href={`/feedback/${row.original.id}`} className="row-link">
              {row.original.dish_label ?? t("unknown_dish")}
            </Link>
          </div>
        ),
      },
      { id: "rating", header: t("col_rating"), cell: ({ row }) => (row.original.rating === "down" ? "👎" : "👍") },
      {
        id: "reason",
        header: t("col_reason"),
        cell: ({ row }) => (row.original.reason ? t(`reason_${row.original.reason}`) : "—"),
      },
      {
        id: "confidence",
        header: t("col_confidence"),
        cell: ({ row }) => <span className="num">{formatRatio(row.original.confidence, 0)}</span>,
      },
      {
        id: "where",
        header: t("col_where"),
        cell: ({ row }) =>
          [row.original.country, row.original.locale?.toUpperCase()].filter(Boolean).join(" · ") || "—",
      },
      { id: "status", header: t("col_status"), cell: ({ row }) => <FeedbackStatusTag status={row.original.status} /> },
      {
        id: "created_at",
        header: t("col_created"),
        cell: ({ row }) => <span suppressHydrationWarning>{formatRelative(row.original.created_at)}</span>,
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
          <SegmentFilter
            label={t("col_rating")}
            param="rating"
            fallback="down"
            options={[
              { value: "down", label: `👎 ${t("negative")}` },
              { value: "up", label: `👍 ${t("positive")}` },
            ]}
          />
          <SelectFilter
            label={t("col_reason")}
            param="reason"
            allLabel={tc("all")}
            options={FEEDBACK_REASONS.map((v) => ({ value: v, label: t(`reason_${v}`) }))}
          />
          <SelectFilter
            label={t("col_status")}
            param="status"
            allLabel={tc("all")}
            options={FEEDBACK_STATUSES.map((v) => ({ value: v, label: t(`status_${v}`) }))}
          />
          <SelectFilter
            label={t("col_confidence")}
            param="max_confidence"
            allLabel={tc("all")}
            options={[0.5, 0.7, 0.9].map((v) => ({
              value: String(v),
              label: t("max_confidence", { value: formatRatio(v, 0) }),
            }))}
          />
        </>
      }
    />
  );
}

"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useMemo } from "react";

import { DataTable, type Column } from "@/components/ui/DataTable";
import { Tag } from "@/components/ui/Tags";
import type { components } from "@/lib/api/schema";
import { formatDateTime, formatNumber, formatRatio } from "@/lib/format";

type Campaign = components["schemas"]["Campaign"];

const TONE = { draft: "", scheduled: "orange", sending: "blue", sent: "green", canceled: "red" } as const;

export function CampaignStatusTag({ status }: { status: Campaign["status"] }) {
  const t = useTranslations("admin.campaigns");
  return <Tag tone={TONE[status]}>{t(`status_${status}`)}</Tag>;
}

export function CampaignsTable({
  rows,
  total,
  page,
  pageSize,
}: {
  rows: Campaign[];
  total: number;
  page: number;
  pageSize: number;
}) {
  const t = useTranslations("admin.campaigns");
  const columns = useMemo<Column<Campaign>[]>(
    () => [
      {
        id: "title",
        header: t("col_title"),
        cell: ({ row }) => (
          <div>
            <Link href={`/campaigns/${row.original.id}`} className="row-link">
              {row.original.title.fr ?? Object.values(row.original.title)[0] ?? "—"}
            </Link>
            <div className="faint small">{row.original.created_by ?? ""}</div>
          </div>
        ),
      },
      { id: "status", header: t("col_status"), cell: ({ row }) => <CampaignStatusTag status={row.original.status} /> },
      { id: "scheduled_at", header: t("col_scheduled"), cell: ({ row }) => formatDateTime(row.original.scheduled_at) },
      {
        id: "audience",
        header: t("col_audience"),
        cell: ({ row }) => <span className="num">{formatNumber(row.original.audience_count)}</span>,
      },
      {
        id: "sent",
        header: t("col_sent"),
        cell: ({ row }) => <span className="num">{formatNumber(row.original.sent_count)}</span>,
      },
      {
        id: "open_rate",
        header: t("col_open_rate"),
        cell: ({ row }) => <span className="num">{formatRatio(row.original.open_rate)}</span>,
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
    />
  );
}

"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useMemo } from "react";

import { DataTable, type Column } from "@/components/ui/DataTable";
import { SearchFilter, SelectFilter } from "@/components/ui/Filters";
import { Tag, TicketStatusTag } from "@/components/ui/Tags";
import type { components } from "@/lib/api/schema";
import { TICKET_CATEGORIES, TICKET_STATUSES } from "@/lib/domain";
import { formatRelative } from "@/lib/format";

type Row = components["schemas"]["AdminTicketRow"];

export function TicketsTable({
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
  const t = useTranslations("admin.support");
  const tc = useTranslations("admin.common");
  const columns = useMemo<Column<Row>[]>(
    () => [
      {
        id: "subject",
        header: t("col_subject"),
        cell: ({ row }) => (
          <div>
            <Link href={`/support/${row.original.id}`} className="row-link">
              {`#${row.original.number} · ${row.original.subject}`}
            </Link>
            <div className="faint small">{row.original.email ?? "—"}</div>
          </div>
        ),
      },
      {
        id: "category",
        header: t("col_category"),
        cell: ({ row }) => (row.original.category ? t(`cat_${row.original.category}`) : "—"),
      },
      { id: "status", header: t("col_status"), cell: ({ row }) => <TicketStatusTag status={row.original.status} /> },
      {
        id: "priority",
        header: t("col_priority"),
        cell: ({ row }) =>
          row.original.priority === "high" ? (
            <Tag tone="red">{t("priority_high")}</Tag>
          ) : (
            t(`priority_${row.original.priority ?? "normal"}`)
          ),
      },
      {
        id: "assignee",
        header: t("col_assignee"),
        cell: ({ row }) => row.original.assignee ?? <span className="faint">{t("unassigned")}</span>,
      },
      {
        id: "updated_at",
        header: t("col_updated"),
        cell: ({ row }) => <span suppressHydrationWarning>{formatRelative(row.original.updated_at)}</span>,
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
            label={t("col_status")}
            param="status"
            allLabel={tc("all")}
            options={TICKET_STATUSES.map((v) => ({ value: v, label: t(`status_${v}`) }))}
          />
          <SelectFilter
            label={t("col_category")}
            param="category"
            allLabel={tc("all")}
            options={TICKET_CATEGORIES.map((v) => ({ value: v, label: t(`cat_${v}`) }))}
          />
          <SelectFilter
            label={t("col_assignee")}
            param="assignee"
            allLabel={tc("all")}
            options={[
              { value: "me", label: t("assignee_me") },
              { value: "none", label: t("unassigned") },
            ]}
          />
        </>
      }
    />
  );
}

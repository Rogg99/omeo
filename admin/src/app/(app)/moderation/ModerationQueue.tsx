"use client";

import { useRouter } from "next/navigation";
import { useTranslations } from "next-intl";
import { useMemo } from "react";

import { DataTable, type Column } from "@/components/ui/DataTable";
import { SearchFilter, SegmentFilter } from "@/components/ui/Filters";
import { Tag } from "@/components/ui/Tags";
import { useAction } from "@/hooks/use-action";
import { formatRelative } from "@/lib/format";
import type { BlogCommentRow, ModerationCounts } from "@/server/data/blog";

import { moderateComment } from "./actions";

type Queue = "pending" | "reported" | "hidden" | "visible";
type Action = "approve" | "hide" | "delete";

const STATUS_TONE = { pending: "amber", visible: "green", hidden: "red" } as const;

/** Site public : le site redirige vers la bonne rubrique de l'article. */
const SITE = "https://my-omeo.app";

export function ModerationQueue({
  queue,
  rows,
  counts,
  total,
  page,
  pageSize,
  canResolve,
}: {
  queue: Queue;
  rows: BlogCommentRow[];
  counts: ModerationCounts;
  total: number;
  page: number;
  pageSize: number;
  canResolve: boolean;
}) {
  const t = useTranslations("admin.moderation");
  const router = useRouter();
  const { run, busy } = useAction(moderateComment);

  const columns = useMemo<Column<BlogCommentRow>[]>(() => {
    async function moderate(row: BlogCommentRow, action: Action) {
      if (action === "delete" && !window.confirm(t("delete_confirm"))) return;
      const reason = action === "hide" ? (window.prompt(t("hide_reason")) ?? undefined) : undefined;
      if (action === "hide" && reason === undefined) return;
      const result = await run({ id: row.id, action, ...(reason ? { reason } : {}) }, { success: t(`done_${action}`) });
      if (result.ok) router.refresh();
    }

    return [
      {
        id: "comment",
        header: t("col_comment"),
        cell: ({ row }) => (
          <div className="stack" style={{ gap: 4, maxWidth: 520 }}>
            <p style={{ whiteSpace: "pre-wrap", overflowWrap: "anywhere", margin: 0 }}>{row.original.body}</p>
            <a
              className="faint small"
              href={`${SITE}/fr/blog/article/${row.original.article.slug}`}
              target="_blank"
              rel="noopener noreferrer"
            >
              {row.original.article.title}
              {row.original.parent_id ? ` · ${t("reply")}` : ""}
            </a>
          </div>
        ),
      },
      {
        id: "author",
        header: t("col_author"),
        cell: ({ row }) =>
          row.original.author ? (
            <div className="stack" style={{ gap: 2 }}>
              <span>{row.original.author.name || "—"}</span>
              <span className="faint small">{row.original.author.email}</span>
            </div>
          ) : (
            "—"
          ),
      },
      {
        id: "status",
        header: t("col_status"),
        cell: ({ row }) => (
          <div className="stack" style={{ gap: 4 }}>
            <Tag tone={STATUS_TONE[row.original.status]}>{t(`status_${row.original.status}`)}</Tag>
            {row.original.moderation_reason ? (
              <span className="faint small">
                {t.has(`reason_${row.original.moderation_reason}`)
                  ? t(`reason_${row.original.moderation_reason}`)
                  : row.original.moderation_reason}
              </span>
            ) : null}
          </div>
        ),
      },
      {
        id: "reports",
        header: t("col_reports"),
        cell: ({ row }) => {
          const reasons = Object.entries(row.original.report_reasons);
          return reasons.length ? (
            <span className="small">
              {reasons
                .map(([reason, n]) => `${t.has(`report_${reason}`) ? t(`report_${reason}`) : reason} × ${n}`)
                .join(", ")}
            </span>
          ) : (
            <span className="faint">0</span>
          );
        },
      },
      { id: "created", header: t("col_created"), cell: ({ row }) => formatRelative(row.original.created_at) },
      ...(canResolve
        ? [
            {
              id: "actions",
              header: t("col_actions"),
              cell: ({ row }: { row: { original: BlogCommentRow } }) => (
                <div className="row" style={{ gap: 6, flexWrap: "wrap" }}>
                  {row.original.status !== "visible" || row.original.reports_count > 0 ? (
                    <button
                      type="button"
                      className="btn sm"
                      disabled={busy}
                      onClick={() => moderate(row.original, "approve")}
                    >
                      {t("approve")}
                    </button>
                  ) : null}
                  {row.original.status !== "hidden" ? (
                    <button
                      type="button"
                      className="btn sm ghost"
                      disabled={busy}
                      onClick={() => moderate(row.original, "hide")}
                    >
                      {t("hide")}
                    </button>
                  ) : null}
                  <button
                    type="button"
                    className="btn sm danger"
                    disabled={busy}
                    onClick={() => moderate(row.original, "delete")}
                  >
                    {t("delete")}
                  </button>
                </div>
              ),
            } satisfies Column<BlogCommentRow>,
          ]
        : []),
    ];
  }, [t, canResolve, busy, run, router]);

  return (
    <DataTable
      columns={columns}
      data={rows}
      total={total}
      page={page}
      pageSize={pageSize}
      rowKey={(r) => r.id}
      caption={t("title")}
      empty={t(`empty_${queue}`)}
      tools={
        <>
          <SegmentFilter
            label={t("queue")}
            param="queue"
            fallback="pending"
            options={[
              { value: "pending", label: t("queue_pending", { count: counts.pending }) },
              { value: "reported", label: t("queue_reported", { count: counts.reported }) },
              { value: "hidden", label: t("queue_hidden", { count: counts.hidden }) },
              { value: "visible", label: t("queue_visible") },
            ]}
          />
          <SearchFilter label={t("search")} />
        </>
      }
    />
  );
}

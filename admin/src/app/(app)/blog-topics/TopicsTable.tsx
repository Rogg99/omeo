"use client";

import { useRouter } from "next/navigation";
import { useTranslations } from "next-intl";
import { useMemo, useState } from "react";

import { Icon } from "@/components/icons/Icon";
import { ConfirmDialog } from "@/components/ui/ConfirmDialog";
import { DataTable, type Column } from "@/components/ui/DataTable";
import { SearchFilter, SegmentFilter } from "@/components/ui/Filters";
import { Tag } from "@/components/ui/Tags";
import { useAction } from "@/hooks/use-action";
import { formatRelative } from "@/lib/format";
import type { BlogTopic, BlogTopicCounts, BlogTopicPillar, BlogTopicView } from "@/server/data/blog";

import { createTopic, topicAction } from "./actions";

type Action = "reject" | "restore" | "done" | "delete";

const STATUS_TONE = { idea: "blue", drafting: "amber", review: "amber", published: "green", rejected: "red" } as const;
/** Site public : le site redirige vers la bonne rubrique de l'article. */
const SITE = "https://my-omeo.app";

function actionsFor(topic: BlogTopic): Action[] {
  if (topic.status === "rejected") return ["restore", "delete"];
  if (topic.status !== "idea") return [];
  return topic.refresh_of ? ["done", "reject"] : ["reject", "delete"];
}

export function TopicsTable({
  view,
  rows,
  counts,
  total,
  page,
  pageSize,
  canEdit,
}: {
  view: BlogTopicView;
  rows: BlogTopic[];
  counts: BlogTopicCounts;
  total: number;
  page: number;
  pageSize: number;
  canEdit: boolean;
}) {
  const t = useTranslations("admin.topics");
  const router = useRouter();
  const { run, busy } = useAction(topicAction);

  const columns = useMemo<Column<BlogTopic>[]>(() => {
    async function act(topic: BlogTopic, action: Action) {
      if (action === "delete" && !window.confirm(t("delete_confirm"))) return;
      const reason = action === "reject" ? (window.prompt(t("reject_reason")) ?? undefined) : undefined;
      if (action === "reject" && reason === undefined) return;
      const result = await run(
        { id: topic.id, action, ...(reason ? { reason } : {}) },
        { success: t(`done_${action}`) },
      );
      if (result.ok) router.refresh();
    }

    return [
      {
        id: "topic",
        header: t("col_topic"),
        cell: ({ row }) => {
          const topic = row.original;
          const linked = topic.refresh_of ?? topic.article;
          return (
            <div className="stack" style={{ gap: 4, maxWidth: 520 }}>
              <b style={{ overflowWrap: "anywhere" }}>{topic.title}</b>
              {topic.keyword ? <span className="faint small">{t("keyword", { keyword: topic.keyword })}</span> : null}
              {linked ? (
                topic.status === "published" || topic.refresh_of ? (
                  <a
                    className="small"
                    href={`${SITE}/fr/blog/article/${linked.slug}`}
                    target="_blank"
                    rel="noopener noreferrer"
                  >
                    {linked.title}
                  </a>
                ) : (
                  <a className="small" href={`/content/blog-articles/${linked.id}`}>
                    {t("open_draft", { title: linked.title })}
                  </a>
                )
              ) : null}
            </div>
          );
        },
      },
      { id: "pillar", header: t("col_pillar"), cell: ({ row }) => <Tag>{row.original.pillar.name}</Tag> },
      {
        id: "status",
        header: t("col_status"),
        cell: ({ row }) => (
          <div className="stack" style={{ gap: 4 }}>
            <Tag tone={STATUS_TONE[row.original.status]}>
              {row.original.refresh_of && row.original.status === "idea"
                ? t("status_refresh")
                : t(`status_${row.original.status}`)}
            </Tag>
            {row.original.note ? <span className="faint small">{row.original.note}</span> : null}
            {row.original.attempts ? (
              <span className="faint small">{t("attempts", { count: row.original.attempts })}</span>
            ) : null}
          </div>
        ),
      },
      {
        id: "sources",
        header: t("col_sources"),
        cell: ({ row }) => <span className="num">{row.original.sources_count}</span>,
      },
      { id: "created", header: t("col_created"), cell: ({ row }) => formatRelative(row.original.created_at) },
      ...(canEdit
        ? [
            {
              id: "actions",
              header: t("col_actions"),
              cell: ({ row }: { row: { original: BlogTopic } }) => (
                <div className="row" style={{ gap: 6, flexWrap: "wrap" }}>
                  {actionsFor(row.original).map((action) => (
                    <button
                      key={action}
                      type="button"
                      className={
                        action === "delete" ? "btn sm danger" : action === "reject" ? "btn sm ghost" : "btn sm"
                      }
                      disabled={busy}
                      onClick={() => act(row.original, action)}
                    >
                      {t(action)}
                    </button>
                  ))}
                </div>
              ),
            } satisfies Column<BlogTopic>,
          ]
        : []),
    ];
  }, [t, canEdit, busy, run, router]);

  return (
    <DataTable
      columns={columns}
      data={rows}
      total={total}
      page={page}
      pageSize={pageSize}
      rowKey={(r) => r.id}
      caption={t("title")}
      empty={t(`empty_${view}`)}
      tools={
        <>
          <SegmentFilter
            label={t("view")}
            param="view"
            fallback="ideas"
            options={[
              { value: "ideas", label: t("view_ideas", { count: counts.ideas }) },
              { value: "refresh", label: t("view_refresh", { count: counts.refresh }) },
              { value: "drafting", label: t("view_drafting") },
              { value: "review", label: t("view_review") },
              { value: "published", label: t("view_published") },
              { value: "rejected", label: t("view_rejected", { count: counts.rejected }) },
            ]}
          />
          <SearchFilter label={t("search")} />
        </>
      }
    />
  );
}

/** Nouvelle idée : titre, rubrique, mot-clé visé (facultatif). */
export function NewTopicDialog({ pillars }: { pillars: BlogTopicPillar[] }) {
  const t = useTranslations("admin.topics");
  const router = useRouter();
  const { run } = useAction(createTopic);
  const [title, setTitle] = useState("");
  const [keyword, setKeyword] = useState("");
  const [pillarId, setPillarId] = useState(pillars[0]?.id ?? "");
  const valid = title.trim().length >= 5 && Boolean(pillarId);

  return (
    <ConfirmDialog
      trigger={
        <button type="button" className="btn primary" disabled={!pillars.length}>
          <Icon name="plus" />
          {t("new")}
        </button>
      }
      title={t("new")}
      description={t("new_hint")}
      confirmLabel={t("create")}
      canConfirm={valid}
      onConfirm={async () => {
        const result = await run(
          { title: title.trim(), pillar_id: pillarId, ...(keyword.trim() ? { keyword: keyword.trim() } : {}) },
          { success: t("created") },
        );
        if (result.ok) {
          setTitle("");
          setKeyword("");
          router.refresh();
        }
        return result.ok;
      }}
    >
      <div className="f">
        <label htmlFor="topic-title">{t("field_title")}</label>
        <input
          id="topic-title"
          value={title}
          minLength={5}
          maxLength={200}
          onChange={(e) => setTitle(e.target.value)}
        />
      </div>
      <div className="row">
        <div className="f">
          <label htmlFor="topic-pillar">{t("col_pillar")}</label>
          <select id="topic-pillar" value={pillarId} onChange={(e) => setPillarId(e.target.value)}>
            {pillars.map((p) => (
              <option key={p.id} value={p.id}>
                {p.name}
              </option>
            ))}
          </select>
        </div>
        <div className="f">
          <label htmlFor="topic-keyword">{t("field_keyword")}</label>
          <input id="topic-keyword" value={keyword} maxLength={120} onChange={(e) => setKeyword(e.target.value)} />
        </div>
      </div>
    </ConfirmDialog>
  );
}

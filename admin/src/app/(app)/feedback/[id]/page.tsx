import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import type { components } from "@/lib/api/schema";
import { formatDateTime, formatNumber, formatRatio } from "@/lib/format";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { FeedbackStatusTag } from "../FeedbackTable";
import { ResolvePanel } from "./ResolvePanel";

type Item = components["schemas"]["AnalysisItem"];

export async function generateMetadata({ params }: PageProps<"/feedback/[id]">): Promise<Metadata> {
  const { id } = await params;
  return { title: `${(await getTranslations("admin.nav"))("feedback")} · ${id.slice(0, 8)}` };
}

function Items({ title, items, empty }: { title: string; items?: Item[]; empty: string }) {
  return (
    <section className="card">
      <div className="ch">
        <h3>{title}</h3>
      </div>
      {items?.length ? (
        items.map((it, i) => (
          <div key={`${it.food_id}-${i}`} className="list-i">
            <span className="grow">{it.label}</span>
            <span className="num">{formatNumber(it.grams)} g</span>
            {it.confidence !== undefined ? (
              <span className="faint small num">{formatRatio(it.confidence, 0)}</span>
            ) : null}
          </div>
        ))
      ) : (
        <div className="empty">{empty}</div>
      )}
    </section>
  );
}

/** Un avis : ce que l'IA a vu, ce que l'utilisateur a corrigé, et les suites à donner. */
export default async function FeedbackDetailPage({ params }: PageProps<"/feedback/[id]">) {
  const { ctx, can } = await requirePermission("feedback.view");
  const { id } = await params;
  const [f, t, tn] = await Promise.all([
    load(source.feedback.get(id, ctx)),
    getTranslations("admin.feedback"),
    getTranslations("admin.nav"),
  ]);

  return (
    <div className="page">
      <PageHeader
        crumbs={[{ href: "/feedback", label: tn("feedback") }]}
        title={`${f.rating === "down" ? "👎" : "👍"} ${f.dish_label ?? t("unknown_dish")}`}
        subtitle={
          <span className="row">
            <FeedbackStatusTag status={f.status} />
            <span>{formatDateTime(f.created_at)}</span>
            {f.reason ? <span>{t(`reason_${f.reason}`)}</span> : null}
          </span>
        }
      />
      <div className="g-21 grid">
        <div className="stack">
          <section className="card">
            <div className="ch">
              <h3>{t("input")}</h3>
            </div>
            {f.photo ? (
              // eslint-disable-next-line @next/next/no-img-element -- photo servie par le CDN de l'API (URL signée)
              <img
                src={f.photo.url}
                alt={t("photo_alt")}
                style={{ maxWidth: "100%", maxHeight: 360, borderRadius: 12, objectFit: "contain" }}
              />
            ) : null}
            {f.input_text ? <p className="mt1">« {f.input_text} »</p> : null}
            {f.comment ? (
              <div className="note info mt">
                <span>
                  <b>{t("user_comment")} :</b> {f.comment}
                </span>
              </div>
            ) : null}
            <dl className="kv mt">
              <dt>{t("col_confidence")}</dt>
              <dd>{formatRatio(f.confidence, 0)}</dd>
              <dt>{t("model")}</dt>
              <dd>{[f.model, f.prompt_version].filter(Boolean).join(" · ") || "—"}</dd>
              <dt>{t("col_where")}</dt>
              <dd>{[f.country, f.locale?.toUpperCase()].filter(Boolean).join(" · ") || "—"}</dd>
              {f.handled_by ? (
                <>
                  <dt>{t("handled_by")}</dt>
                  <dd>{[f.handled_by, f.handled_action].filter(Boolean).join(" · ")}</dd>
                </>
              ) : null}
            </dl>
          </section>
          <div className="g2 grid">
            <Items title={t("ai_items")} items={f.ai_items} empty={t("no_items")} />
            <Items title={t("corrected_items")} items={f.corrected_items} empty={t("no_correction")} />
          </div>
          {f.ai_raw ? (
            <details className="card">
              <summary>{t("ai_raw")}</summary>
              <pre className="small" style={{ overflow: "auto", maxHeight: 320 }}>
                {JSON.stringify(f.ai_raw, null, 2)}
              </pre>
            </details>
          ) : null}
        </div>
        {can("feedback.resolve") ? (
          <ResolvePanel
            id={f.id}
            status={f.status}
            dishLabel={f.dish_label ?? ""}
            canSearchDishes={can("content.view")}
            canEditContent={can("content.view")}
          />
        ) : null}
      </div>
    </div>
  );
}

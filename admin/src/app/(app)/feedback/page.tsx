import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { Kpi } from "@/components/ui/Kpi";
import { PageHeader } from "@/components/ui/PageHeader";
import { FEEDBACK_REASONS, FEEDBACK_STATUSES } from "@/lib/domain";
import { formatNumber, formatRatio } from "@/lib/format";
import { isoDate, num, oneOf, pageOf, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { FeedbackTable } from "./FeedbackTable";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("feedback") };
}

/** Avis sur les analyses (👎 d'abord) et plats les plus contestés. */
export default async function FeedbackPage({ searchParams }: PageProps<"/feedback">) {
  const { ctx } = await requirePermission("feedback.view");
  const params = (await searchParams) as RawParams;
  const from = isoDate(params, "from");
  const to = isoDate(params, "to");
  const [data, stats, t] = await Promise.all([
    load(
      source.feedback.list(
        {
          ...pageOf(params),
          rating: oneOf(params, "rating", ["up", "down"] as const) ?? "down",
          reason: oneOf(params, "reason", FEEDBACK_REASONS),
          status: oneOf(params, "status", FEEDBACK_STATUSES),
          max_confidence: num(params, "max_confidence"),
          from,
          to,
        },
        ctx,
      ),
    ),
    load(source.feedback.stats({ from, to }, ctx)),
    getTranslations("admin.feedback"),
  ]);
  const contested = stats.top_contested?.slice(0, 3) ?? [];
  const worstCountry = [...(stats.by_country ?? [])].sort((a, b) => (b.negative_rate ?? 0) - (a.negative_rate ?? 0))[0];

  return (
    <div className="page">
      <PageHeader title={t("title")} subtitle={t("subtitle", { count: data.count })} />
      <div className="g4 grid" style={{ marginBottom: 16 }}>
        {contested.map((c, i) => (
          <Kpi
            key={c.dish ?? i}
            label={t("contested", { rank: i + 1 })}
            value={c.dish ?? "—"}
            delta={t("negatives", { count: c.negatives ?? 0 })}
          />
        ))}
        {worstCountry ? (
          <Kpi
            label={t("worst_country")}
            value={worstCountry.country ?? "—"}
            delta={t("negative_rate", {
              rate: formatRatio(worstCountry.negative_rate),
              total: formatNumber(worstCountry.total),
            })}
          />
        ) : null}
      </div>
      <FeedbackTable rows={data.results} total={data.count} page={data.page} pageSize={data.page_size} />
    </div>
  );
}

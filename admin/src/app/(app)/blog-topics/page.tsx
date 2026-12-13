import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { oneOf, pageOf, str, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { NewTopicDialog, TopicsTable } from "./TopicsTable";

const VIEWS = ["ideas", "refresh", "drafting", "review", "published", "rejected"] as const;

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("blog_topics") };
}

/** Idées de sujets du bot : réserve (ordre de reprise), suggestions de mise à jour Search Console, en cours, écartées. */
export default async function BlogTopicsPage({ searchParams }: PageProps<"/blog-topics">) {
  const staff = await requirePermission("content.view");
  const { ctx } = staff;
  const params = (await searchParams) as RawParams;
  const view = oneOf(params, "view", VIEWS) ?? "ideas";
  const [data, t] = await Promise.all([
    load(source.blog.topics({ ...pageOf(params), view, q: str(params, "q", 100) }, ctx)),
    getTranslations("admin.topics"),
  ]);
  const canEdit = staff.can("content.edit");
  return (
    <div className="page">
      <PageHeader
        title={t("title")}
        subtitle={t("subtitle")}
        actions={canEdit ? <NewTopicDialog pillars={data.pillars} /> : undefined}
      />
      <TopicsTable
        view={view}
        rows={data.results}
        counts={data.counts}
        total={data.count}
        page={data.page}
        pageSize={data.page_size}
        canEdit={canEdit}
      />
    </div>
  );
}

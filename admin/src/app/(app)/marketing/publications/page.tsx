import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { oneOf, pageOf, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { MarketingTabs } from "../MarketingTabs";
import { PUBLICATION_STATUSES } from "../constants";
import { PublicationsTable } from "../tables";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.marketing"))("tab_publications") };
}

/** Calendrier de diffusion : publication manuelle, annulation, performances. */
export default async function Page({ searchParams }: PageProps<"/marketing/publications">) {
  const { ctx } = await requirePermission("marketing.view");
  const params = (await searchParams) as RawParams;
  const t = await getTranslations("admin.marketing");
  const data = await load(
    source.marketing.publications({ ...pageOf(params), status: oneOf(params, "status", PUBLICATION_STATUSES) }, ctx),
  );
  return (
    <div className="page">
      <PageHeader title={t("tab_publications")} subtitle={t("publications_sub")} />
      <MarketingTabs current="/publications" />
      <PublicationsTable rows={data.results} total={data.count} page={data.page} pageSize={data.page_size} />
    </div>
  );
}

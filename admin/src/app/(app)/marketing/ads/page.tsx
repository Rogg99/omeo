import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { pageOf, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { MarketingTabs } from "../MarketingTabs";
import { AdsTable } from "../tables";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.marketing"))("tab_ads") };
}

/** Campagnes publicitaires : budget, résultats, pause automatique. */
export default async function Page({ searchParams }: PageProps<"/marketing/ads">) {
  const { ctx } = await requirePermission("marketing.view");
  const params = (await searchParams) as RawParams;
  const t = await getTranslations("admin.marketing");
  const data = await load(source.marketing.ads({ ...pageOf(params) }, ctx));
  return (
    <div className="page">
      <PageHeader title={t("tab_ads")} subtitle={t("ads_sub")} />
      <MarketingTabs current="/ads" />
      <AdsTable rows={data.results} total={data.count} page={data.page} pageSize={data.page_size} />
    </div>
  );
}

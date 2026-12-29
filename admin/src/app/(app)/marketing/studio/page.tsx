import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { oneOf, pageOf, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { MarketingTabs } from "../MarketingTabs";
import { ASSET_STATUSES } from "../constants";
import { AssetsTable } from "../tables";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.marketing"))("tab_studio") };
}

/** Pièces produites par le studio, avec le contrôle automatique des textes. */
export default async function Page({ searchParams }: PageProps<"/marketing/studio">) {
  const { ctx } = await requirePermission("marketing.view");
  const params = (await searchParams) as RawParams;
  const t = await getTranslations("admin.marketing");
  const data = await load(
    source.marketing.assets({ ...pageOf(params), status: oneOf(params, "status", ASSET_STATUSES) }, ctx),
  );
  return (
    <div className="page">
      <PageHeader title={t("tab_studio")} subtitle={t("studio_sub")} />
      <MarketingTabs current="/studio" />
      <AssetsTable rows={data.results} total={data.count} page={data.page} pageSize={data.page_size} />
    </div>
  );
}

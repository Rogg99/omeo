import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { oneOf, pageOf, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { MarketingTabs } from "../MarketingTabs";
import { TRIGGERS } from "../constants";
import { RetentionTable } from "../tables";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.marketing"))("tab_retention") };
}

/** Parcours de résiliation et de remboursement, offres proposées et réponses. */
export default async function Page({ searchParams }: PageProps<"/marketing/retention">) {
  const { ctx } = await requirePermission("marketing.view");
  const params = (await searchParams) as RawParams;
  const t = await getTranslations("admin.marketing");
  const data = await load(
    source.marketing.retention({ ...pageOf(params), trigger: oneOf(params, "trigger", TRIGGERS) }, ctx),
  );
  return (
    <div className="page">
      <PageHeader title={t("tab_retention")} subtitle={t("retention_sub")} />
      <MarketingTabs current="/retention" />
      <RetentionTable rows={data.results} total={data.count} page={data.page} pageSize={data.page_size} />
    </div>
  );
}

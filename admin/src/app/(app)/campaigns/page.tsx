import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { Icon } from "@/components/icons/Icon";
import { PageHeader } from "@/components/ui/PageHeader";
import { pageOf, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { CampaignsTable } from "./CampaignsTable";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("campaigns") };
}

/** Campagnes de notifications : brouillons, programmées, envoyées (taux d'ouverture calculé par l'API). */
export default async function CampaignsPage({ searchParams }: PageProps<"/campaigns">) {
  const { ctx, can } = await requirePermission("campaigns.view");
  const params = (await searchParams) as RawParams;
  const [data, t] = await Promise.all([
    load(source.campaigns.list(pageOf(params), ctx)),
    getTranslations("admin.campaigns"),
  ]);
  return (
    <div className="page">
      <PageHeader
        title={t("title")}
        subtitle={t("subtitle", { count: data.count })}
        actions={
          can("campaigns.edit") ? (
            <Link href="/campaigns/new" className="btn primary">
              <Icon name="plus" />
              {t("new")}
            </Link>
          ) : null
        }
      />
      <CampaignsTable rows={data.results} total={data.count} page={data.page} pageSize={data.page_size} />
    </div>
  );
}

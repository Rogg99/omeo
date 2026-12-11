import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { pageOf, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { PromoDialog, PromoTable } from "./PromoTable";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("promo") };
}

/** Codes promo : liste, création et modification (`billing.promo_manage`). */
export default async function PromoPage({ searchParams }: PageProps<"/billing/promo">) {
  const { ctx, can } = await requirePermission("billing.view");
  const params = (await searchParams) as RawParams;
  const [data, plans, t] = await Promise.all([
    load(source.billing.promoCodes(pageOf(params), ctx)),
    load(source.billing.plans(ctx)),
    getTranslations("admin.billing"),
  ]);
  const planCodes = plans.map((p) => p.code).filter((c): c is string => Boolean(c));
  const canManage = can("billing.promo_manage");
  return (
    <div className="page">
      <PageHeader
        title={t("promo_title")}
        subtitle={t("promo_subtitle", { count: data.count })}
        actions={canManage ? <PromoDialog planCodes={planCodes} /> : null}
      />
      <PromoTable
        rows={data.results}
        total={data.count}
        page={data.page}
        pageSize={data.page_size}
        planCodes={planCodes}
        canManage={canManage}
      />
    </div>
  );
}

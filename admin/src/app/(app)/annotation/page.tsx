import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { ANNOTATOR_STATUSES, ANNOTATOR_TIERS } from "@/lib/domain";
import { oneOf, pageOf, str, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { AnnotatorsTable } from "./AnnotatorsTable";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("annotation") };
}

/** Annotateurs (F16) : palier, score, tendance, volume et gain de la semaine ; filtres dans l'URL. */
export default async function AnnotatorsPage({ searchParams }: PageProps<"/annotation">) {
  const { ctx, can } = await requirePermission("annotation.view");
  const params = (await searchParams) as RawParams;
  const t = await getTranslations("admin.annotation");
  const query = {
    ...pageOf(params),
    q: str(params, "q", 80),
    country: str(params, "country", 2)?.toUpperCase(),
    tier: oneOf(params, "tier", ANNOTATOR_TIERS),
    status: oneOf(params, "status", ANNOTATOR_STATUSES),
    ordering: oneOf(params, "ordering", ["score", "volume", "recent"] as const),
  };
  const data = await load(source.annotation.list(query, ctx));

  return (
    <div className="page">
      <PageHeader
        title={t("title")}
        subtitle={t("subtitle", { count: data.count })}
        actions={
          can("annotation.payroll_view") ? (
            <Link href="/annotation/payroll" className="btn ghost">
              {t("payroll_link")}
            </Link>
          ) : null
        }
      />
      <AnnotatorsTable rows={data.results} total={data.count} page={data.page} pageSize={data.page_size} />
    </div>
  );
}

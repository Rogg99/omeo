import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { oneOf, pageOf, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { BetaTable } from "./BetaTable";

const STATUSES = ["pending", "confirmed", "approved", "rejected", "unsubscribed"] as const;

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("beta") };
}

/** Testeurs inscrits depuis le site : validation, puis envoi des versions bêta par email. */
export default async function BetaPage({ searchParams }: PageProps<"/beta">) {
  const { ctx, can } = await requirePermission("beta.view");
  const params = (await searchParams) as RawParams;
  const status = oneOf(params, "status", STATUSES) ?? "confirmed";
  const [data, t] = await Promise.all([
    load(source.beta.list({ ...pageOf(params), status }, ctx)),
    getTranslations("admin.beta"),
  ]);
  return (
    <div className="page">
      <PageHeader title={t("title")} subtitle={t("subtitle", { count: data.count })} />
      <BetaTable rows={data.results} status={status} statuses={STATUSES} canManage={can("beta.manage")} />
    </div>
  );
}

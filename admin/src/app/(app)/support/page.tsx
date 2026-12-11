import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { TICKET_CATEGORIES, TICKET_STATUSES } from "@/lib/domain";
import { oneOf, pageOf, str, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { TicketsTable } from "./TicketsTable";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("support") };
}

/** File des demandes de support : recherche, état, catégorie, personne assignée. */
export default async function SupportPage({ searchParams }: PageProps<"/support">) {
  const { ctx } = await requirePermission("support.view");
  const params = (await searchParams) as RawParams;
  const t = await getTranslations("admin.support");
  const data = await load(
    source.support.tickets(
      {
        ...pageOf(params),
        q: str(params, "q"),
        status: oneOf(params, "status", TICKET_STATUSES),
        category: oneOf(params, "category", TICKET_CATEGORIES),
        assignee: oneOf(params, "assignee", ["me", "none"] as const),
      },
      ctx,
    ),
  );
  return (
    <div className="page">
      <PageHeader title={t("title")} subtitle={t("subtitle", { count: data.count })} />
      <TicketsTable rows={data.results} total={data.count} page={data.page} pageSize={data.page_size} />
    </div>
  );
}

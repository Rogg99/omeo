import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { CHANNELS, PAYMENT_STATUSES, SUBSCRIPTION_STATUSES } from "@/lib/domain";
import { isoDate, oneOf, pageOf, str, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";
import type { StaffContext } from "@/server/data/types";

import { PaymentsTable, SubscriptionsTable } from "./BillingTables";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("billing") };
}

const TABS = ["subscriptions", "payments"] as const;

/** Abonnements et paiements : deux onglets, filtres dans l'URL, remboursement des paiements web. */
export default async function BillingPage({ searchParams }: PageProps<"/billing">) {
  const { ctx } = await requirePermission("billing.view");
  const params = (await searchParams) as RawParams;
  const tab = oneOf(params, "tab", TABS) ?? "subscriptions";
  const t = await getTranslations("admin.billing");
  const channel = oneOf(params, "channel", CHANNELS);

  return (
    <div className="page">
      <PageHeader title={t("title")} subtitle={t("subtitle")} />
      <nav className="tabs" aria-label={t("tabs")}>
        {TABS.map((key) => (
          <Link
            key={key}
            href={key === "subscriptions" ? "/billing" : `/billing?tab=${key}`}
            aria-current={tab === key ? "page" : undefined}
          >
            {t(`tab_${key}`)}
          </Link>
        ))}
      </nav>
      {tab === "subscriptions" ? (
        <Subscriptions
          query={{
            ...pageOf(params),
            q: str(params, "q"),
            status: oneOf(params, "status", SUBSCRIPTION_STATUSES),
            channel,
          }}
          ctx={ctx}
        />
      ) : (
        <Payments
          query={{
            ...pageOf(params),
            status: oneOf(params, "status", PAYMENT_STATUSES),
            channel,
            from: isoDate(params, "from"),
            to: isoDate(params, "to"),
          }}
          ctx={ctx}
        />
      )}
    </div>
  );
}

type Ctx = StaffContext;

async function Subscriptions({ query, ctx }: { query: Parameters<typeof source.billing.subscriptions>[0]; ctx: Ctx }) {
  const data = await load(source.billing.subscriptions(query, ctx));
  return <SubscriptionsTable rows={data.results} total={data.count} page={data.page} pageSize={data.page_size} />;
}

async function Payments({ query, ctx }: { query: Parameters<typeof source.billing.payments>[0]; ctx: Ctx }) {
  const data = await load(source.billing.payments(query, ctx));
  return <PaymentsTable rows={data.results} total={data.count} page={data.page} pageSize={data.page_size} />;
}

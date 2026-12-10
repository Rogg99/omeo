import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { PlansTable, QuotasEditor } from "./PlansEditors";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("plans") };
}

/** Offres et quotas. Toute modification passe par une validation à quatre yeux (API). */
export default async function PlansPage() {
  const { ctx, can } = await requirePermission("billing.view");
  const [plans, quotas, t] = await Promise.all([
    load(source.billing.plans(ctx)),
    load(source.billing.quotas(ctx)),
    getTranslations("admin.billing"),
  ]);
  return (
    <div className="page">
      <PageHeader title={t("plans_title")} subtitle={t("plans_subtitle")} />
      <div className="stack">
        <PlansTable plans={plans} canEdit={can("billing.plans_edit")} />
        <QuotasEditor rules={quotas} canEdit={can("billing.quotas_edit")} />
      </div>
    </div>
  );
}

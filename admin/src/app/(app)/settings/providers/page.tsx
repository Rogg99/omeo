import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { ProvidersEditor } from "./ProvidersEditor";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("providers") };
}

/** Fournisseurs de paiement web et d'IA : rien n'est figé, tout se configure ici. */
export default async function ProvidersPage() {
  const { ctx, can } = await requirePermission("settings.view");
  const [providers, t] = await Promise.all([load(source.integrations.list(ctx)), getTranslations("admin.providers")]);
  return (
    <div className="page">
      <PageHeader title={t("title")} subtitle={t("subtitle")} />
      <ProvidersEditor providers={providers} canEdit={can("settings.edit")} />
    </div>
  );
}

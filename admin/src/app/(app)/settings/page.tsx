import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { SettingsEditor } from "./SettingsEditor";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("settings") };
}

/** Réglages de l'application : constantes de calcul, IA, essais, parrainage, notifications… */
export default async function SettingsPage() {
  const { ctx, can } = await requirePermission("settings.view");
  const [settings, t] = await Promise.all([load(source.settings.get(ctx)), getTranslations("admin.settings")]);
  return (
    <div className="page">
      <PageHeader title={t("title")} subtitle={t("subtitle")} />
      <SettingsEditor settings={settings} canEdit={can("settings.edit")} />
    </div>
  );
}

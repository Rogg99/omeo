import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { requirePermission } from "@/server/auth";

import { CampaignEditor } from "../CampaignEditor";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.campaigns"))("new") };
}

export default async function NewCampaignPage() {
  await requirePermission("campaigns.edit");
  const [t, tn] = await Promise.all([getTranslations("admin.campaigns"), getTranslations("admin.nav")]);
  return (
    <div className="page">
      <PageHeader crumbs={[{ href: "/campaigns", label: tn("campaigns") }]} title={t("new")} />
      <CampaignEditor />
    </div>
  );
}

import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { InviteDialog, TeamTable } from "./TeamTable";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("team") };
}

/** Membres de l'équipe : rôles, double authentification, accès. Toute action exige un step-up. */
export default async function TeamPage() {
  const { ctx, me } = await requirePermission("team.manage");
  const [members, t] = await Promise.all([load(source.team.list(ctx)), getTranslations("admin.team")]);
  return (
    <div className="page">
      <PageHeader title={t("title")} subtitle={t("subtitle", { count: members.length })} actions={<InviteDialog />} />
      <TeamTable members={members} meId={me.id} />
    </div>
  );
}

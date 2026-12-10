import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { formatNumber, formatRatio } from "@/lib/format";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { CampaignEditor } from "../CampaignEditor";
import { CampaignStatusTag } from "../CampaignsTable";

export async function generateMetadata({ params }: PageProps<"/campaigns/[id]">): Promise<Metadata> {
  const { id } = await params;
  return { title: `${(await getTranslations("admin.nav"))("campaigns")} · ${id.slice(0, 8)}` };
}

/** Une campagne : éditable tant qu'elle est en brouillon, puis résultats d'envoi. */
export default async function CampaignPage({ params }: PageProps<"/campaigns/[id]">) {
  const { ctx } = await requirePermission("campaigns.view");
  const { id } = await params;
  const [c, t, tn] = await Promise.all([
    load(source.campaigns.get(id, ctx)),
    getTranslations("admin.campaigns"),
    getTranslations("admin.nav"),
  ]);
  return (
    <div className="page">
      <PageHeader
        crumbs={[{ href: "/campaigns", label: tn("campaigns") }]}
        title={c.title.fr ?? Object.values(c.title)[0] ?? "—"}
        subtitle={
          <span className="row">
            <CampaignStatusTag status={c.status} />
            {c.status === "sent" || c.status === "sending"
              ? t("results", {
                  sent: formatNumber(c.sent_count),
                  opened: formatNumber(c.opened_count),
                  rate: formatRatio(c.open_rate),
                })
              : null}
          </span>
        }
      />
      <CampaignEditor key={`${c.id}-${c.status}`} campaign={c} />
    </div>
  );
}

import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { oneOf, pageOf, str, type RawParams } from "@/lib/search-params";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { ModerationQueue } from "./ModerationQueue";

const QUEUES = ["pending", "reported", "hidden", "visible"] as const;

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("moderation") };
}

/** Commentaires du blog : en attente (texte suspect), signalés, masqués. */
export default async function ModerationPage({ searchParams }: PageProps<"/moderation">) {
  const staff = await requirePermission("feedback.view");
  const { ctx } = staff;
  const params = (await searchParams) as RawParams;
  const queue = oneOf(params, "queue", QUEUES) ?? "pending";
  const [data, t] = await Promise.all([
    load(source.blog.comments({ ...pageOf(params), queue, q: str(params, "q", 100) }, ctx)),
    getTranslations("admin.moderation"),
  ]);
  return (
    <div className="page">
      <PageHeader title={t("title")} subtitle={t("subtitle")} />
      <ModerationQueue
        queue={queue}
        rows={data.results}
        counts={data.counts}
        total={data.count}
        page={data.page}
        pageSize={data.page_size}
        canResolve={staff.can("feedback.resolve")}
      />
    </div>
  );
}

import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { TicketStatusTag } from "@/components/ui/Tags";
import { formatDateTime } from "@/lib/format";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

import { ReplyBox, TicketSettings } from "./TicketPanels";

export async function generateMetadata({ params }: PageProps<"/support/[id]">): Promise<Metadata> {
  const { id } = await params;
  return { title: `${(await getTranslations("admin.nav"))("support")} · ${id.slice(0, 8)}` };
}

/** Une demande : fil des échanges (notes internes comprises), réglages et réponse. */
export default async function TicketPage({ params }: PageProps<"/support/[id]">) {
  const { ctx, can } = await requirePermission("support.view");
  const { id } = await params;
  const canReply = can("support.reply");
  const [ticket, templates, t, tn] = await Promise.all([
    load(source.support.ticket(id, ctx)),
    canReply ? load(source.support.templates(ctx)) : Promise.resolve([]),
    getTranslations("admin.support"),
    getTranslations("admin.nav"),
  ]);

  return (
    <div className="page">
      <PageHeader
        crumbs={[{ href: "/support", label: tn("support") }]}
        title={`#${ticket.number} · ${ticket.subject}`}
        subtitle={
          <span className="row">
            <TicketStatusTag status={ticket.status} />
            {ticket.user_id && can("users.view") ? (
              <Link href={`/users/${ticket.user_id}`} className="row-link">
                {ticket.email ?? ticket.user_id.slice(0, 8)}
              </Link>
            ) : (
              (ticket.email ?? "—")
            )}
          </span>
        }
      />
      <div className="g-21 grid">
        <div className="stack">
          <section className="card" aria-label={t("thread")}>
            <ol className="stack" style={{ listStyle: "none", margin: 0, padding: 0 }}>
              {ticket.messages.map((m) => (
                <li
                  key={m.id}
                  className={m.direction === "internal_note" ? "note warn" : "card"}
                  style={m.direction === "inbound" ? { background: "var(--bg-elev)" } : undefined}
                >
                  <div className="small">
                    <b>{m.direction === "inbound" ? (ticket.email ?? t("user")) : (m.author ?? t("team"))}</b>
                    <span className="faint">
                      {" · "}
                      {formatDateTime(m.created_at)}
                      {m.direction === "internal_note"
                        ? ` · ${t("internal_note")}`
                        : m.direction === "outbound"
                          ? ` · ${t("sent_reply")}`
                          : ""}
                    </span>
                  </div>
                  <p className="mt1" style={{ whiteSpace: "pre-wrap" }}>
                    {m.body}
                  </p>
                  {m.attachments?.length ? (
                    <div className="row">
                      {m.attachments.map((a, i) => (
                        <a
                          key={a.url}
                          href={a.url}
                          target="_blank"
                          rel="noreferrer noopener"
                          className="row-link small"
                        >
                          {t("attachment", { n: i + 1 })}
                        </a>
                      ))}
                    </div>
                  ) : null}
                </li>
              ))}
            </ol>
          </section>
          {canReply ? <ReplyBox ticketId={ticket.id} status={ticket.status} templates={templates} /> : null}
        </div>
        <TicketSettings
          ticket={{
            id: ticket.id,
            status: ticket.status,
            priority: ticket.priority,
            category: ticket.category,
            assignee: ticket.assignee ?? null,
          }}
          canEdit={canReply}
          meta={ticket.meta}
        />
      </div>
    </div>
  );
}

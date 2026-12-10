"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { Icon } from "@/components/icons/Icon";
import { useStaff } from "@/components/providers/StaffProvider";
import { useAction } from "@/hooks/use-action";
import type { components } from "@/lib/api/schema";
import { TICKET_CATEGORIES, TICKET_STATUSES } from "@/lib/domain";

import { replyTicket, updateTicket } from "../actions";

type S = components["schemas"];
type Status = S["TicketStatus"];
type Template = { id: string; name: string; category?: S["TicketCategory"]; body: S["I18nText"] };
const PRIORITIES = ["low", "normal", "high"] as const;

type TicketInfo = {
  id: string;
  status: Status;
  priority?: string;
  category?: S["TicketCategory"];
  assignee: string | null;
};

/** Réglages de la demande : chaque changement est enregistré aussitôt (et journalisé par l'API). */
export function TicketSettings({
  ticket,
  canEdit,
  meta,
}: {
  ticket: TicketInfo;
  canEdit: boolean;
  meta?: Record<string, unknown>;
}) {
  const t = useTranslations("admin.support");
  const { staff } = useStaff();
  const { run, busy } = useAction(updateTicket);
  const save = (change: Record<string, unknown>) => void run({ id: ticket.id, ...change }, { success: t("updated") });
  const mine = ticket.assignee !== null && (ticket.assignee === staff.name || ticket.assignee === staff.email);
  const context = Object.entries(meta ?? {}).filter(([, v]) => typeof v === "string" || typeof v === "number");

  return (
    <section className="card" aria-busy={busy}>
      <div className="ch">
        <h3>{t("settings")}</h3>
      </div>
      <div className="stack">
        <div className="f">
          <label htmlFor="ticket-status">{t("col_status")}</label>
          <select
            id="ticket-status"
            disabled={!canEdit || busy}
            value={ticket.status}
            onChange={(e) => save({ status: e.target.value })}
          >
            {TICKET_STATUSES.map((s) => (
              <option key={s} value={s}>
                {t(`status_${s}`)}
              </option>
            ))}
          </select>
        </div>
        <div className="f">
          <label htmlFor="ticket-priority">{t("col_priority")}</label>
          <select
            id="ticket-priority"
            disabled={!canEdit || busy}
            value={ticket.priority ?? "normal"}
            onChange={(e) => save({ priority: e.target.value })}
          >
            {PRIORITIES.map((p) => (
              <option key={p} value={p}>
                {t(`priority_${p}`)}
              </option>
            ))}
          </select>
        </div>
        <div className="f">
          <label htmlFor="ticket-category">{t("col_category")}</label>
          <select
            id="ticket-category"
            disabled={!canEdit || busy}
            value={ticket.category ?? ""}
            onChange={(e) => save({ category: e.target.value })}
          >
            {ticket.category ? null : <option value="">—</option>}
            {TICKET_CATEGORIES.map((c) => (
              <option key={c} value={c}>
                {t(`cat_${c}`)}
              </option>
            ))}
          </select>
        </div>
        <div className="f">
          <span className="label">{t("col_assignee")}</span>
          <div className="row">
            <span className="grow">{ticket.assignee ?? <span className="faint">{t("unassigned")}</span>}</span>
            {canEdit && !mine ? (
              <button
                type="button"
                className="btn sm ghost"
                disabled={busy}
                onClick={() => save({ assignee_id: staff.id })}
              >
                {t("assign_me")}
              </button>
            ) : null}
            {canEdit && ticket.assignee ? (
              <button
                type="button"
                className="btn sm ghost"
                disabled={busy}
                onClick={() => save({ assignee_id: null })}
              >
                {t("unassign")}
              </button>
            ) : null}
          </div>
        </div>
        {context.length ? (
          <dl className="kv">
            {context.map(([k, v]) => (
              <div key={k} style={{ display: "contents" }}>
                <dt>{k}</dt>
                <dd>{String(v)}</dd>
              </div>
            ))}
          </dl>
        ) : null}
      </div>
    </section>
  );
}

/** Réponse par email (et notification dans l'app) ou note interne, avec modèles. */
export function ReplyBox({ ticketId, status, templates }: { ticketId: string; status: Status; templates: Template[] }) {
  const t = useTranslations("admin.support");
  const { run, busy } = useAction(replyTicket);
  const [kind, setKind] = useState<"reply" | "internal_note">("reply");
  const [body, setBody] = useState("");
  const [templateId, setTemplateId] = useState<string | undefined>();

  async function send(setStatus?: Status) {
    const result = await run(
      {
        id: ticketId,
        kind,
        body,
        ...(templateId ? { template_id: templateId } : {}),
        ...(setStatus ? { set_status: setStatus } : {}),
      },
      { success: kind === "reply" ? t("reply_sent") : t("note_added") },
    );
    if (result.ok) {
      setBody("");
      setTemplateId(undefined);
    }
  }

  return (
    <section className="card">
      <div className="tabs" role="tablist" aria-label={t("compose")}>
        {(["reply", "internal_note"] as const).map((k) => (
          <button
            key={k}
            type="button"
            role="tab"
            aria-selected={kind === k}
            className={kind === k ? "on" : undefined}
            onClick={() => setKind(k)}
          >
            {t(`kind_${k}`)}
          </button>
        ))}
      </div>
      <div className="f mt">
        <label htmlFor="reply-body" className="sr-only">
          {t(`kind_${kind}`)}
        </label>
        <textarea id="reply-body" rows={6} maxLength={5000} value={body} onChange={(e) => setBody(e.target.value)} />
      </div>
      <div className="row mt">
        {kind === "reply" ? (
          <span className="small faint row">
            <Icon name="bell" />
            {t("reply_hint")}
          </span>
        ) : null}
        <span className="grow" />
        {templates.length && kind === "reply" ? (
          <label>
            <span className="sr-only">{t("template")}</span>
            <select
              className="filter-select"
              value={templateId ?? ""}
              onChange={(e) => {
                const tpl = templates.find((x) => x.id === e.target.value);
                setTemplateId(tpl?.id);
                if (tpl) setBody(tpl.body.fr ?? Object.values(tpl.body)[0] ?? "");
              }}
            >
              <option value="">{t("template")}</option>
              {templates.map((tpl) => (
                <option key={tpl.id} value={tpl.id}>
                  {tpl.name}
                </option>
              ))}
            </select>
          </label>
        ) : null}
        <button type="button" className="btn ghost" disabled={busy || !body.trim()} onClick={() => void send()}>
          <Icon name={kind === "reply" ? "send" : "note"} />
          {kind === "reply" ? t("send") : t("add_note")}
        </button>
        {kind === "reply" && status !== "resolved" ? (
          <button
            type="button"
            className="btn primary"
            disabled={busy || !body.trim()}
            onClick={() => void send("resolved")}
          >
            <Icon name="check" />
            {t("send_and_resolve")}
          </button>
        ) : null}
      </div>
    </section>
  );
}

"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import type { components } from "@/lib/api/schema";
import { TICKET_CATEGORIES, TICKET_STATUSES } from "@/lib/domain";
import { staffAction } from "@/server/action";
import source from "@/server/data/source";

type Detail = components["schemas"]["TicketDetail"];

const updateSchema = z.object({
  id: z.uuid(),
  status: z.enum(TICKET_STATUSES).optional(),
  priority: z.enum(["low", "normal", "high"]).optional(),
  category: z.enum(TICKET_CATEGORIES).optional(),
  assignee_id: z.uuid().nullable().optional(),
});

/** État, priorité, catégorie ou personne assignée (`support.reply`). */
export async function updateTicket(raw: unknown): Promise<ActionResult<Detail>> {
  return staffAction(raw, updateSchema, ({ id, ...input }, ctx) => source.support.update(id, input, ctx));
}

const replySchema = z.object({
  id: z.uuid(),
  kind: z.enum(["reply", "internal_note"]),
  body: z.string().trim().min(1).max(5000),
  template_id: z.uuid().optional(),
  set_status: z.enum(TICKET_STATUSES).optional(),
});

/** Réponse à l'utilisateur (email et notification) ou note interne. */
export async function replyTicket(raw: unknown): Promise<ActionResult<Detail>> {
  return staffAction(raw, replySchema, ({ id, ...input }, ctx) => source.support.reply(id, input, ctx));
}

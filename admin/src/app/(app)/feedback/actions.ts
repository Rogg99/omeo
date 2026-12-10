"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import type { components } from "@/lib/api/schema";
import { staffAction } from "@/server/action";
import source from "@/server/data/source";

type Resolved = { status: string; created_content_id?: string | null };

const resolveSchema = z.object({
  id: z.uuid(),
  action: z.enum(["handled", "ignore", "create_dish", "create_food", "add_alias", "report_defect"]),
  dish_id: z.uuid().optional(),
  alias: z.string().trim().min(1).max(80).optional(),
  note: z.string().trim().max(1000).optional(),
});

/** Traite un avis : le classer, l'ignorer, créer un brouillon de plat/aliment, ajouter un alias, signaler un défaut. */
export async function resolveFeedback(raw: unknown): Promise<ActionResult<Resolved>> {
  return staffAction(raw, resolveSchema, ({ id, ...input }, ctx) => source.feedback.resolve(id, input, ctx));
}

export type FeedbackDetail = components["schemas"]["AdminFeedbackDetail"];

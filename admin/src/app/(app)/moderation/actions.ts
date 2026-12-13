"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import { staffAction } from "@/server/action";
import type { BlogCommentRow } from "@/server/data/blog";
import source from "@/server/data/source";

const moderateSchema = z.object({
  id: z.uuid(),
  action: z.enum(["approve", "hide", "delete"]),
  reason: z.string().trim().max(200).optional(),
});

/** Approuve (solde les signalements), masque ou supprime un commentaire du blog. */
export async function moderateComment(raw: unknown): Promise<ActionResult<BlogCommentRow | null>> {
  return staffAction(raw, moderateSchema, ({ id, ...input }, ctx) => source.blog.moderate(id, input, ctx));
}

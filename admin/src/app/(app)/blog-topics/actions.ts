"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import { staffAction } from "@/server/action";
import type { BlogTopic } from "@/server/data/blog";
import source from "@/server/data/source";

const createSchema = z.object({
  title: z.string().trim().min(5).max(200),
  keyword: z.string().trim().max(120).optional(),
  pillar_id: z.uuid(),
});

const actionSchema = z.object({
  id: z.uuid(),
  action: z.enum(["reject", "restore", "done", "delete"]),
  reason: z.string().trim().max(300).optional(),
});

/** Ajoute une idée de sujet : le bot la reprendra quand viendra la semaine de sa rubrique. */
export async function createTopic(raw: unknown): Promise<ActionResult<BlogTopic>> {
  return staffAction(raw, createSchema, (input, ctx) => source.blog.createTopic(input, ctx));
}

/** Écarte, remet en idée, marque une mise à jour comme faite, ou supprime un sujet. */
export async function topicAction(raw: unknown): Promise<ActionResult<BlogTopic | null>> {
  return staffAction(raw, actionSchema, ({ id, ...input }, ctx) => source.blog.topicAction(id, input, ctx));
}

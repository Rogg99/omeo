"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import type { components } from "@/lib/api/schema";
import { staffAppliedAction } from "@/server/action";
import source from "@/server/data/source";

type Settings = components["schemas"]["Settings"];

const SECTIONS = [
  "four_eyes",
  "billing",
  "nutrition",
  "ai",
  "app",
  "trial",
  "referral",
  "challenges",
  "notifications",
  "beta",
] as const;

/**
 * Sections modifiées des réglages, avec un motif. Les bornes et le détail des champs sont vérifiés
 * par l'API (seule autorité) ; ici on se limite à la forme : sections connues, objets JSON.
 */
const schema = z
  .object({ reason: z.string().trim().min(3).max(500) })
  .extend(
    Object.fromEntries(SECTIONS.map((s) => [s, z.record(z.string(), z.unknown()).optional()])) as Record<
      (typeof SECTIONS)[number],
      z.ZodOptional<z.ZodRecord<z.ZodString, z.ZodUnknown>>
    >,
  )
  .strict();

/** Step-up et motif ; quatre yeux si une constante `nutrition.*` change (imposés par l'API). */
export async function updateSettings(raw: unknown): Promise<ActionResult<Settings>> {
  return staffAppliedAction(raw, schema, (input, ctx) => source.settings.update(input as Settings, ctx));
}

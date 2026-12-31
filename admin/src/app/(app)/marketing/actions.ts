"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import type { components } from "@/lib/api/schema";
import { staffAction } from "@/server/action";
import source from "@/server/data/source";

type S = components["schemas"];
type SeedResult = { created: number };

/** Liste fermée du contrat (AppDeeplink) : l'app ne sait ouvrir que ces écrans. */
const APP_DEEPLINKS = [
  "omeo://home",
  "omeo://journal",
  "omeo://meals/camera",
  "omeo://meals/catalog",
  "omeo://progress",
  "omeo://progress/weight",
  "omeo://programs",
  "omeo://challenges",
  "omeo://recipes",
  "omeo://training",
  "omeo://sport",
  "omeo://rewards",
  "omeo://referral",
  "omeo://plus",
  "omeo://subscription",
  "omeo://weekly-card",
  "omeo://year-review",
  "omeo://help",
  "omeo://blog",
  "omeo://profile",
  "",
] as const satisfies readonly S["AppDeeplink"][];

/** Décision critique validée ou refusée par l'opérateur (journalisée par l'API). */
export async function resolveDecision(raw: unknown): Promise<ActionResult<S["MarketingDecision"]>> {
  return staffAction(raw, z.object({ id: z.uuid(), decision: z.enum(["approve", "refuse"]) }), (input, ctx) =>
    source.marketing.resolveDecision(input.id, input.decision, ctx),
  );
}

/** Gel des envois d'un pays (deuil, crise) : motif obligatoire. */
export async function freezeCountry(raw: unknown): Promise<ActionResult<null>> {
  return staffAction(
    raw,
    z.object({
      country: z
        .string()
        .trim()
        .regex(/^[A-Za-z]{2}$/)
        .transform((v) => v.toUpperCase()),
      reason: z.string().trim().min(3).max(300),
    }),
    (input, ctx) => source.marketing.freeze(input, ctx),
  );
}

export async function liftFreeze(raw: unknown): Promise<ActionResult<null>> {
  return staffAction(raw, z.object({ country: z.string().regex(/^[A-Z]{2}$/) }), (input, ctx) =>
    source.marketing.liftFreeze(input.country, ctx),
  );
}

/** Change le statut d'un moment (suspension) ou corrige une date lunaire confirmée. */
export async function updateMoment(raw: unknown): Promise<ActionResult<S["MarketingMoment"]>> {
  return staffAction(
    raw,
    z.object({
      id: z.uuid(),
      status: z.enum(["planned", "suspended"]).optional(),
      starts_on: z.iso.date().optional(),
      ends_on: z.iso.date().optional(),
      promo_code: z.string().trim().max(40).nullable().optional(),
      poster_upload_id: z.uuid().nullable().optional(),
      audience: z.enum(["all", "free"]).optional(),
      deeplink: z.enum(APP_DEEPLINKS).optional(),
    }),
    ({ id, ...patch }, ctx) => source.marketing.updateMoment(id, patch, ctx),
  );
}

export async function seedMoments(raw: unknown): Promise<ActionResult<SeedResult>> {
  return staffAction(raw, z.object({ year: z.number().int().min(2026).max(2100) }), (input, ctx) =>
    source.marketing.seedMoments(input.year, ctx),
  );
}

export async function publicationAction(raw: unknown): Promise<ActionResult<S["MarketingPublication"]>> {
  return staffAction(
    raw,
    z.object({
      id: z.uuid(),
      action: z.enum(["published", "metrics", "cancel"]),
      external_id: z.string().trim().max(255).optional(),
      impressions: z.number().int().min(0).optional(),
    }),
    ({ id, ...input }, ctx) => source.marketing.publicationAction(id, input, ctx),
  );
}

/** Pause, reprise ou fin d'une campagne publicitaire. */
export async function adAction(raw: unknown): Promise<ActionResult<S["AdCampaign"]>> {
  return staffAction(raw, z.object({ id: z.uuid(), action: z.enum(["pause", "resume", "end"]) }), (input, ctx) =>
    source.marketing.adAction(input.id, input.action, ctx),
  );
}

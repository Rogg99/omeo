"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import type { components } from "@/lib/api/schema";
import { COUNTRIES, GOALS, TIERS } from "@/lib/domain";
import { LOCALES } from "@/lib/locales";
import { staffAction, staffAppliedAction } from "@/server/action";
import source from "@/server/data/source";

type Campaign = components["schemas"]["Campaign"];

const text = (max: number) => z.partialRecord(z.enum(LOCALES), z.string().trim().max(max));

const segment = z.object({
  locales: z.array(z.enum(LOCALES)).max(LOCALES.length).optional(),
  countries: z.array(z.enum(COUNTRIES)).max(COUNTRIES.length).optional(),
  tiers: z.array(z.enum(TIERS)).max(TIERS.length).optional(),
  goals: z.array(z.enum(GOALS)).max(GOALS.length).optional(),
  inactive_days_min: z.number().int().min(1).max(365).nullable().optional(),
});

const input = z.object({
  title: text(65).refine((v) => Boolean(v.fr), { message: "fr_required" }),
  body: text(240).refine((v) => Boolean(v.fr), { message: "fr_required" }),
  deeplink: z.string().trim().max(200).nullable(),
  segment,
  scheduled_at: z.iso.datetime({ offset: true }).nullable(),
});

/** Création (sans `id`) ou modification d'un brouillon (`campaigns.edit`). */
export async function saveCampaign(raw: unknown): Promise<ActionResult<Campaign>> {
  return staffAction(raw, input.extend({ id: z.uuid().optional() }), ({ id, ...body }, ctx) =>
    id ? source.campaigns.update(id, body, ctx) : source.campaigns.create(body, ctx),
  );
}

/** Nombre de destinataires d'un segment, calculé par l'API (consentement marketing compris). */
export async function campaignAudience(raw: unknown): Promise<ActionResult<{ count: number }>> {
  return staffAction(raw, z.object({ segment }), ({ segment: s }, ctx) => source.campaigns.audience(s, ctx), {
    refreshPage: false,
  });
}

/** Programmer, annuler (step-up, quatre yeux) ou s'envoyer un test. */
export async function campaignAction(raw: unknown): Promise<ActionResult<Campaign>> {
  return staffAppliedAction(
    raw,
    z.object({ id: z.uuid(), action: z.enum(["schedule", "cancel", "send_test"]) }),
    ({ id, action }, ctx) => source.campaigns.action(id, action, ctx),
  );
}

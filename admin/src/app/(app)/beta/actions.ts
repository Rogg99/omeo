"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import { staffAction } from "@/server/action";
import type { BetaRelease, BetaTester } from "@/server/data/beta";
import source from "@/server/data/source";

const decisionSchema = z.object({ id: z.uuid(), decision: z.enum(["approve", "reject"]) });

/** Valide (email avec le lien de la dernière version) ou refuse un testeur dont l'email est confirmé. */
export async function decideBetaTester(raw: unknown): Promise<ActionResult<BetaTester>> {
  return staffAction(raw, decisionSchema, ({ id, decision }, ctx) => source.beta.decide(id, decision, ctx));
}

/** Envoie la version bêta courante (Réglages > beta) aux testeurs validés qui ne l'ont pas reçue. */
export async function sendBetaRelease(raw: unknown): Promise<ActionResult<BetaRelease>> {
  return staffAction(raw, z.object({}), (_input, ctx) => source.beta.release(ctx));
}

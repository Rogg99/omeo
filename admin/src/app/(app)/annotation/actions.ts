"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import type { components } from "@/lib/api/schema";
import { staffAction } from "@/server/action";
import source from "@/server/data/source";

type S = components["schemas"];

const id = z.uuid();
const reason = z.string().trim().min(3).max(500);
const day = z.iso.date();

/** Remise à niveau, suspension, réactivation, validateur : motif obligatoire, journalisé par l'API. */
export async function setAnnotatorStatus(raw: unknown): Promise<ActionResult<S["AdminAnnotatorDetail"]>> {
  return staffAction(
    raw,
    z.object({
      id,
      action: z.enum(["retrain", "suspend", "reactivate", "grant_validator", "revoke_validator"]),
      reason,
    }),
    ({ id: annotatorId, ...input }, ctx) => source.annotation.setStatus(annotatorId, input, ctx),
  );
}

/** Régularisation en cents (négative pour un avis frauduleux), appliquée au prochain relevé. */
export async function addAdjustment(raw: unknown): Promise<ActionResult<S["AdminAnnotatorDetail"]>> {
  return staffAction(
    raw,
    z.object({
      id,
      cents: z
        .number()
        .int()
        .min(-5000)
        .max(5000)
        .refine((v) => v !== 0),
      reason: z.string().trim().min(3).max(300),
    }),
    ({ id: annotatorId, ...input }, ctx) => source.annotation.adjust(annotatorId, input, ctx),
  );
}

/** Ticket d'envoi direct de la preuve vers le stockage privé (le fichier ne passe pas par l'admin). */
export async function createProofUpload(raw: unknown): Promise<ActionResult<S["UploadTicket"]>> {
  return staffAction(
    raw,
    z.object({
      content_type: z.enum(["image/jpeg", "image/png", "image/webp"]),
      size: z.number().int().min(1).max(5_242_880),
    }),
    (input, ctx) => source.annotation.createProofUpload(input, ctx),
    { refreshPage: false },
  );
}

/** Enregistre un paiement fait hors Omeo (step-up imposé par l'API). */
export async function markPaid(raw: unknown): Promise<ActionResult<S["AdminPayrollRow"]>> {
  return staffAction(
    raw,
    z.object({
      id,
      reference: z
        .string()
        .trim()
        .regex(/^[A-Za-z0-9._/-]{4,80}$/),
      paid_on: day,
      upload_id: z.uuid(),
    }),
    ({ id: statementId, ...input }, ctx) => source.annotation.markPaid(statementId, input, ctx),
  );
}

export async function cancelPaid(raw: unknown): Promise<ActionResult<S["AdminPayrollRow"]>> {
  return staffAction(raw, z.object({ id, reason: z.string().trim().min(3).max(300) }), (input, ctx) =>
    source.annotation.cancelPaid(input.id, input.reason, ctx),
  );
}

/** URL signée de 2 minutes ; consultation journalisée par l'API. */
export async function viewProof(raw: unknown): Promise<ActionResult<{ url: string; expires_in: number }>> {
  return staffAction(raw, z.object({ id }), (input, ctx) => source.annotation.proof(input.id, ctx), {
    refreshPage: false,
  });
}

export async function resendReport(raw: unknown): Promise<ActionResult<{ sent: boolean }>> {
  return staffAction(raw, z.object({ week: day }), (input, ctx) => source.annotation.resendReport(input.week, ctx));
}

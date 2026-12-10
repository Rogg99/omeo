"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import type { components } from "@/lib/api/schema";
import { staffAppliedAction } from "@/server/action";
import source from "@/server/data/source";

const refundSchema = z.object({
  id: z.uuid(),
  amount_cents: z.number().int().min(1).optional(),
  confirm: z.string().trim().max(254).optional(),
  reason: z.string().trim().min(3).max(500),
});

/** Remboursement d'un paiement web : step-up, et quatre yeux au-delà du seuil (imposés par l'API). */
export async function refundPayment(raw: unknown): Promise<ActionResult<components["schemas"]["AdminPaymentRow"]>> {
  return staffAppliedAction(raw, refundSchema, ({ id, ...input }, ctx) => source.billing.refund(id, input, ctx));
}

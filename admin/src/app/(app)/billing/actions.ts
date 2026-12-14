"use server";

import { z } from "zod";

import type { ActionResult } from "@/lib/action-result";
import type { components } from "@/lib/api/schema";
import { staffAction, staffAppliedAction } from "@/server/action";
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

const planSchema = z.object({
  code: z.string().min(1).max(40),
  price_cents: z.number().int().min(0).max(100_000),
  active: z.boolean(),
  is_featured: z.boolean(),
  is_public: z.boolean(),
  // Produit du forfait chez chaque agrégateur web (Chariow : lien de paiement ou prd_…)
  web_product_ids: z
    .object({ chariow: z.string().max(300), stripe: z.string().max(300) })
    .partial()
    .optional(),
});

/** Modification d'une offre (prix, mise en avant, publication, produit Chariow, activation) : toujours à quatre yeux. */
export async function updatePlan(raw: unknown): Promise<ActionResult<components["schemas"]["AdminPlan"]>> {
  return staffAppliedAction(raw, planSchema, ({ code, ...plan }, ctx) => source.billing.updatePlan(code, plan, ctx));
}

const quotaSchema = z.object({
  rules: z
    .array(
      z.object({
        plan_tier: z.enum(["trial", "free", "plus"]),
        feature: z.enum(["photo_analysis", "text_analysis", "challenges_active"]),
        limit: z.number().int().min(0).max(100_000).nullable(),
        period: z.enum(["day", "month", "trial"]),
      }),
    )
    .max(50),
});

/** Remplacement de toutes les règles de quotas : toujours à quatre yeux. */
export async function replaceQuotas(raw: unknown): Promise<ActionResult<components["schemas"]["QuotaRule"][]>> {
  return staffAppliedAction(raw, quotaSchema, ({ rules }, ctx) => source.billing.replaceQuotas(rules, ctx));
}

const promoSchema = z.object({
  id: z.uuid().optional(),
  code: z
    .string()
    .trim()
    .toUpperCase()
    .regex(/^[A-Z0-9_-]{3,32}$/),
  kind: z.enum(["percent", "amount", "free_days"]),
  value: z.number().int().min(1).max(100_000),
  plan_codes: z.array(z.string().max(40)).max(10).optional(),
  max_redemptions: z.number().int().min(1).max(1_000_000).nullable(),
  valid_from: z.iso.date(),
  valid_until: z.iso.date().nullable(),
  active: z.boolean(),
});

/** Création ou modification d'un code promo (`billing.promo_manage`). */
export async function savePromo(raw: unknown): Promise<ActionResult<components["schemas"]["PromoCode"]>> {
  return staffAction(raw, promoSchema, ({ id, valid_from, valid_until, ...rest }, ctx) => {
    const promo = {
      ...rest,
      valid_from: `${valid_from}T00:00:00Z`,
      valid_until: valid_until ? `${valid_until}T23:59:59Z` : null,
    };
    return id ? source.billing.updatePromo(id, promo, ctx) : source.billing.createPromo(promo, ctx);
  });
}

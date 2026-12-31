"use server";

import { z } from "zod";

import type { FormState } from "@/lib/form-state";
import source from "@/server/data/source";
import { formValues, invalidState, problemState, rateLimited } from "@/server/forms";
import { requestContext } from "@/server/request";

const schema = z.object({ token: z.string().trim().min(16).max(512) });

/** Désinscription explicite (bouton) : les antivirus de messagerie ouvrent les liens sans le vouloir. */
export async function unsubscribe(_previous: FormState, formData: FormData): Promise<FormState> {
  const ctx = await requestContext();
  const parsed = schema.safeParse(formValues(formData));
  if (!parsed.success) return invalidState(parsed.error);
  const blocked = await rateLimited("unsubscribe", ctx);
  if (blocked) return blocked;
  const result = await source.auth.unsubscribeMarketing(parsed.data.token, ctx);
  return result.ok ? { status: "success", data: null } : problemState(result.problem);
}

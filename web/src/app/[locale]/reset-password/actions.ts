"use server";

import { getTranslations } from "next-intl/server";
import { z } from "zod";

import type { FormState } from "@/lib/form-state";
import source from "@/server/data/source";
import { formValues, invalidState, problemState, rateLimited } from "@/server/forms";
import { requestContext } from "@/server/request";

// Les règles de complexité sont vérifiées par l'API (contrat : 10 à 128 caractères).
const schema = z.object({
  token: z.string().trim().min(16).max(512),
  password: z.string().min(10).max(128),
  confirm: z.string().max(128),
});

export async function resetPassword(_previous: FormState, formData: FormData): Promise<FormState> {
  const ctx = await requestContext();
  const parsed = schema.safeParse(formValues(formData));
  if (!parsed.success) return invalidState(parsed.error);
  if (parsed.data.password !== parsed.data.confirm) {
    const t = await getTranslations("web.reset_password");
    return { status: "error", message: t("mismatch"), fields: ["confirm"] };
  }
  const blocked = await rateLimited("reset-password", ctx);
  if (blocked) return blocked;
  const result = await source.auth.resetPassword(parsed.data.token, parsed.data.password, ctx);
  return result.ok ? { status: "success", data: null } : problemState(result.problem);
}

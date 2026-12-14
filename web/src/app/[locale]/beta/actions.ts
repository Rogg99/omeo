"use server";

import { z } from "zod";

import type { FormState } from "@/lib/form-state";
import source from "@/server/data/source";
import {
  formValues,
  invalidState,
  missingCaptcha,
  problemState,
  rateLimited,
} from "@/server/forms";
import { requestContext } from "@/server/request";

const signupSchema = z.object({
  email: z.email().trim().max(254),
  name: z.string().trim().max(80).optional(),
  platform: z.enum(["android", "ios"]),
  consent: z.literal("on"),
  captcha: z.string().max(2048).optional(),
});
const tokenSchema = z.object({ token: z.string().trim().min(16).max(500) });

/** Inscription comme testeur : même réponse que l'adresse soit connue ou non (aucune énumération). */
export async function signupBeta(
  _previous: FormState<{ email: string }>,
  formData: FormData,
): Promise<FormState<{ email: string }>> {
  const ctx = await requestContext();
  const parsed = signupSchema.safeParse(formValues(formData));
  if (!parsed.success) return invalidState(parsed.error);
  const blocked =
    (await rateLimited("beta", ctx)) ??
    (await missingCaptcha(parsed.data.captcha));
  if (blocked) return blocked;
  const { email, name, platform, captcha } = parsed.data;
  const result = await source.beta.signup(
    {
      email,
      name: name ?? "",
      platform,
      consent: true,
      ...(captcha ? { captcha } : {}),
    },
    ctx,
  );
  return result.ok
    ? { status: "success", data: { email } }
    : problemState(result.problem);
}

/** Confirmation (ou désinscription) depuis le lien de l'email : toujours après un clic explicite. */
async function withToken(
  scope: string,
  formData: FormData,
  run: (token: string) => ReturnType<typeof source.beta.confirm>,
): Promise<FormState> {
  const ctx = await requestContext();
  const parsed = tokenSchema.safeParse(formValues(formData));
  if (!parsed.success) return invalidState(parsed.error);
  const blocked = await rateLimited(scope, ctx);
  if (blocked) return blocked;
  const result = await run(parsed.data.token);
  return result.ok
    ? { status: "success", data: null }
    : problemState(result.problem);
}

export async function confirmBeta(
  _previous: FormState,
  formData: FormData,
): Promise<FormState> {
  const ctx = await requestContext();
  return withToken("beta-confirm", formData, (token) =>
    source.beta.confirm(token, ctx),
  );
}

export async function unsubscribeBeta(
  _previous: FormState,
  formData: FormData,
): Promise<FormState> {
  const ctx = await requestContext();
  return withToken("beta-unsubscribe", formData, (token) =>
    source.beta.unsubscribe(token, ctx),
  );
}

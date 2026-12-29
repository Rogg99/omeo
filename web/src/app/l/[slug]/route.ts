import type { NextRequest } from "next/server";

import { DEFAULT_LOCALE } from "@/i18n/routing";
import { env, siteOrigin } from "@/server/env";

const SLUG = /^[a-z0-9]{4,40}$/;
const TIMEOUT_MS = 5_000;

/**
 * Lien suivi du moteur marketing (`/l/{slug}`) : l'API compte le clic et renvoie la destination,
 * avec ses paramètres UTM. Seule une adresse https créée dans l'admin est suivie ; sinon, accueil.
 */
export async function GET(request: NextRequest, { params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const home = new URL(`/${DEFAULT_LOCALE}`, siteOrigin);
  if (!SLUG.test(slug)) return Response.redirect(home, 302);
  try {
    const response = await fetch(`${env.API_URL_INTERNAL ?? ""}${env.API_BASE_PATH}/links/${slug}`, {
      headers: { Accept: "application/json", "X-Forwarded-For": request.headers.get("x-forwarded-for") ?? "" },
      signal: AbortSignal.timeout(TIMEOUT_MS),
      cache: "no-store",
    });
    if (!response.ok) return Response.redirect(home, 302);
    const { url } = (await response.json()) as { url?: unknown };
    if (typeof url === "string" && url.startsWith("https://")) return Response.redirect(url, 302);
  } catch {
    // API injoignable : on ne perd pas le visiteur.
  }
  return Response.redirect(home, 302);
}

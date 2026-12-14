import type { NextRequest } from "next/server";

import { DEFAULT_LOCALE, isLocale } from "@/i18n/routing";
import source from "@/server/data/source";
import { siteOrigin } from "@/server/env";
import { normalizeInviteCode, platformOf, storeUrlFor } from "@/server/stores";

/**
 * Cible du QR code : renvoie vers Google Play ou l'App Store selon le téléphone, en conservant le
 * code d'invitation éventuel. Sur ordinateur, ou si le store n'est pas encore publié, renvoie vers la
 * section Télécharger de l'accueil (« Bientôt disponible »).
 */
export async function GET(request: NextRequest) {
  const cookie = request.cookies.get("NEXT_LOCALE")?.value;
  const locale = isLocale(cookie) ? cookie : DEFAULT_LOCALE;
  const config = await source.content.config(locale);
  const urls = config.ok ? (config.data.store_urls ?? {}) : {};
  const code = normalizeInviteCode(request.nextUrl.searchParams.get("code"));
  const store = storeUrlFor(platformOf(request.headers.get("user-agent")), urls, code);
  if (store) return Response.redirect(store, 302);
  return Response.redirect(new URL(`/${locale}#download`, siteOrigin), 302);
}

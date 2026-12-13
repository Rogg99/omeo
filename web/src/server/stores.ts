import "server-only";

import source from "@/server/data/source";

/** Plateforme déduite du User-Agent, pour renvoyer vers le bon store. */
export type Platform = "android" | "ios" | "other";

export function platformOf(userAgent: string | null): Platform {
  if (!userAgent) return "other";
  if (/android/i.test(userAgent)) return "android";
  // iPadOS se présente comme un Mac : il est reconnu à son écran tactile côté client uniquement.
  if (/iphone|ipad|ipod/i.test(userAgent)) return "ios";
  return "other";
}

const INVITE_CODE = /^[A-Z0-9]{3,20}$/;

export function normalizeInviteCode(code: string | null | undefined): string | undefined {
  const value = code?.trim().toUpperCase();
  return value && INVITE_CODE.test(value) ? value : undefined;
}

export type StorePlatform = Exclude<Platform, "other">;

/** Bouton de store visible : lien prêt, ou « Bientôt disponible » tant que l'admin n'a pas renseigné l'URL. */
export type StoreLink = { platform: StorePlatform; url: string } | { platform: StorePlatform; url: null };

const STORES: readonly { platform: StorePlatform; key: "google_play" | "app_store"; host: string }[] = [
  { platform: "android", key: "google_play", host: "play.google.com" },
  { platform: "ios", key: "app_store", host: "apps.apple.com" },
];

/** URL saisie dans l'admin, acceptée seulement en https sur le domaine du store (jamais javascript:, ni un autre site). */
function storeUrl(raw: string | undefined, host: string): URL | null {
  if (!raw?.trim()) return null;
  try {
    const url = new URL(raw.trim());
    return url.protocol === "https:" && url.hostname === host ? url : null;
  } catch {
    return null;
  }
}

/**
 * Boutons des stores à afficher, dans l'ordre Google Play puis App Store, selon les réglages de l'admin
 * (`app.store_visible`, `app.store_urls`). Le code d'invitation suit le lien Google Play (Play Install
 * Referrer : l'app le lit au premier lancement). API injoignable : « Bientôt disponible » partout.
 */
export async function storeLinks(inviteCode?: string): Promise<StoreLink[]> {
  const settings = await source.content.stores();
  const urls = settings.ok ? (settings.data.store_urls ?? {}) : {};
  const visible = settings.ok ? (settings.data.store_visible ?? {}) : {};
  return STORES.filter(({ key }) => visible[key] !== false).map(({ platform, key, host }) => {
    const url = storeUrl(urls[key], host);
    if (url && platform === "android" && inviteCode) {
      url.searchParams.set("referrer", `utm_source=invite&utm_medium=web&invite_code=${inviteCode}`);
    }
    return { platform, url: url ? url.toString() : null };
  });
}

/** Lien prêt pour une plateforme, s'il existe. */
export function availableUrl(links: StoreLink[], platform: Platform): string | undefined {
  return links.find((l) => l.platform === platform)?.url ?? undefined;
}

/** Au moins un store téléchargeable : sinon pas de QR code (il mènerait à « Bientôt disponible »). */
export function anyAvailable(links: StoreLink[]): boolean {
  return links.some((l) => l.url !== null);
}

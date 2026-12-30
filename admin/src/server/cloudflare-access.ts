/**
 * Cloudflare Access devant l'admin : chaque requête doit porter un jeton Access valide
 * (en-tête Cf-Access-Jwt-Assertion, RS256, signé par les clés de l'équipe Zero Trust).
 *
 * Sans cette vérification, quiconque joint l'origine sans passer par Access (autre zone
 * Cloudflare pointée sur le serveur, en-tête recopié) contournerait la protection.
 * WebCrypto uniquement : utilisable dans le proxy Next, sans dépendance.
 */

export const ACCESS_HEADER = "cf-access-jwt-assertion";
const KEYS_TTL_MS = 10 * 60 * 1000;
const CLOCK_SKEW_S = 60;
/** Un `kid` inconnu relance au plus un téléchargement par minute (rotation des clés, sans martelage). */
const REFRESH_MIN_MS = 60 * 1000;

export type AccessConfig = { teamDomain: string; audience: string };
type Jwk = JsonWebKey & { kid?: string };
type FetchKeys = (url: string) => Promise<{ keys: Jwk[] }>;

const defaultFetch: FetchKeys = async (url) => {
  const response = await fetch(url, { cache: "no-store" });
  if (!response.ok) throw new Error(`clés Access indisponibles (${response.status})`);
  return (await response.json()) as { keys: Jwk[] };
};

let cached: { url: string; at: number; keys: Map<string, CryptoKey> } | undefined;

function base64UrlDecode(part: string): Uint8Array<ArrayBuffer> {
  const padded = part
    .replace(/-/g, "+")
    .replace(/_/g, "/")
    .padEnd(Math.ceil(part.length / 4) * 4, "=");
  const binary = atob(padded);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes;
}

function decodeJson(part: string): Record<string, unknown> | undefined {
  try {
    const value: unknown = JSON.parse(new TextDecoder().decode(base64UrlDecode(part)));
    return value && typeof value === "object" ? (value as Record<string, unknown>) : undefined;
  } catch {
    return undefined;
  }
}

async function signingKeys(teamDomain: string, fetchKeys: FetchKeys, now: number, refresh: boolean) {
  const url = `https://${teamDomain}/cdn-cgi/access/certs`;
  if (cached?.url === url && now - cached.at < (refresh ? REFRESH_MIN_MS : KEYS_TTL_MS)) return cached.keys;
  const { keys } = await fetchKeys(url);
  const imported = new Map<string, CryptoKey>();
  for (const jwk of keys) {
    if (!jwk.kid || jwk.kty !== "RSA") continue;
    const { kid, ...material } = jwk;
    imported.set(
      kid,
      await crypto.subtle.importKey("jwk", material, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["verify"]),
    );
  }
  cached = { url, at: now, keys: imported };
  return imported;
}

/** Vrai si le jeton est signé par l'équipe, destiné à cette application et en cours de validité. */
export async function verifyAccessToken(
  token: string | null | undefined,
  config: AccessConfig,
  { fetchKeys = defaultFetch, now = Date.now() }: { fetchKeys?: FetchKeys; now?: number } = {},
): Promise<boolean> {
  const parts = token?.split(".");
  if (!parts || parts.length !== 3) return false;
  const [rawHeader, rawPayload, rawSignature] = parts as [string, string, string];
  const header = decodeJson(rawHeader);
  const payload = decodeJson(rawPayload);
  if (!header || !payload || header.alg !== "RS256" || typeof header.kid !== "string") return false;

  const seconds = Math.floor(now / 1000);
  const audiences = Array.isArray(payload.aud) ? payload.aud : [payload.aud];
  if (!audiences.includes(config.audience)) return false;
  if (payload.iss !== `https://${config.teamDomain}`) return false;
  if (typeof payload.exp !== "number" || payload.exp + CLOCK_SKEW_S < seconds) return false;
  if (typeof payload.nbf === "number" && payload.nbf - CLOCK_SKEW_S > seconds) return false;

  try {
    let keys = await signingKeys(config.teamDomain, fetchKeys, now, false);
    if (!keys.has(header.kid)) keys = await signingKeys(config.teamDomain, fetchKeys, now, true); // rotation
    const key = keys.get(header.kid);
    if (!key) return false;
    const signed = new TextEncoder().encode(`${rawHeader}.${rawPayload}`);
    return await crypto.subtle.verify("RSASSA-PKCS1-v1_5", key, base64UrlDecode(rawSignature), signed);
  } catch {
    return false; // clés injoignables : on refuse plutôt que d'ouvrir
  }
}

/** Pour les tests : oublie les clés en cache. */
export function resetAccessKeys(): void {
  cached = undefined;
}

import type { NextRequest } from "next/server";

import { env } from "@/server/env";

const TOKEN = /^[\w.:-]{10,500}$/;
const TIMEOUT_MS = 5_000;

/** Page minimale, sans script : la désinscription ne part qu'après un clic (les scanners d'emails ouvrent les liens). */
function page(body: string, status = 200): Response {
  const html = `<!doctype html><html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex"><title>Omeo</title></head><body style="font-family:system-ui,sans-serif;max-width:32rem;margin:4rem auto;padding:0 1rem;color:#2b1f17;background:#fbf8f2">${body}</body></html>`;
  return new Response(html, {
    status,
    headers: {
      "Content-Type": "text/html; charset=utf-8",
      "Content-Security-Policy": "default-src 'none'; style-src 'unsafe-inline'; form-action 'self'",
      "Referrer-Policy": "no-referrer",
      "Cache-Control": "no-store",
    },
  });
}

function escapeAttr(value: string): string {
  return value.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
}

/** Lien des emails aux partenaires : confirmation par un bouton. */
export function GET(request: NextRequest) {
  const token = request.nextUrl.searchParams.get("token") ?? "";
  if (!TOKEN.test(token)) return page("<h1>Lien invalide</h1><p>Invalid link.</p>", 400);
  return page(
    `<h1>Ne plus recevoir nos messages</h1><p>Vous ne recevrez plus d'email de partenariat d'Omeo. / You will no longer receive partnership emails from Omeo.</p>` +
      `<form method="post"><input type="hidden" name="token" value="${escapeAttr(token)}"><button type="submit" style="padding:.75rem 1.25rem;border:0;border-radius:999px;background:#5b3f2c;color:#fbf8f2;font-size:1rem">Me désinscrire / Unsubscribe</button></form>`,
  );
}

export async function POST(request: NextRequest) {
  const form = await request.formData();
  const token = String(form.get("token") ?? "");
  if (!TOKEN.test(token)) return page("<h1>Lien invalide</h1><p>Invalid link.</p>", 400);
  try {
    const response = await fetch(`${env.API_URL_INTERNAL ?? ""}${env.API_BASE_PATH}/partners/unsubscribe`, {
      method: "POST",
      headers: { "Content-Type": "application/json", Accept: "application/json" },
      body: JSON.stringify({ token }),
      signal: AbortSignal.timeout(TIMEOUT_MS),
      cache: "no-store",
    });
    if (response.ok) return page("<h1>C'est fait</h1><p>Vous êtes désinscrit. / You are unsubscribed.</p>");
  } catch {
    // réponse générique ci-dessous
  }
  return page("<h1>Réessayez plus tard</h1><p>Please try again later.</p>", 503);
}

import { env } from "@/server/env";

/** Fichier de clé IndexNow : prouve aux moteurs (Bing, Yandex…) que les pings de l'API viennent du site. */
export function GET(): Response {
  if (!env.INDEXNOW_KEY) return new Response("Not found", { status: 404 });
  return new Response(env.INDEXNOW_KEY, {
    headers: { "content-type": "text/plain; charset=utf-8", "cache-control": "public, max-age=86400" },
  });
}

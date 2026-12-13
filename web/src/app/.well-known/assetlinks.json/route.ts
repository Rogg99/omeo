import { env } from "@/server/env";

/**
 * Digital Asset Links : autorise l'app Android à ouvrir les adresses du site (articles du blog).
 * Liste vide tant qu'aucune empreinte n'est configurée : les liens restent alors dans le navigateur.
 */
export function GET(): Response {
  const statements = env.ANDROID_CERT_SHA256.length
    ? [
        {
          relation: ["delegate_permission/common.handle_all_urls"],
          target: { namespace: "android_app", package_name: env.ANDROID_PACKAGE, sha256_cert_fingerprints: env.ANDROID_CERT_SHA256 },
        },
      ]
    : [];
  return Response.json(statements, { headers: { "cache-control": "public, max-age=3600" } });
}

import type { MetadataRoute } from "next";

/** Back-office : rien n'est indexé (doublé par l'en-tête X-Robots-Tag de nginx et la balise robots). */
export default function robots(): MetadataRoute.Robots {
  return { rules: [{ userAgent: "*", disallow: "/" }] };
}

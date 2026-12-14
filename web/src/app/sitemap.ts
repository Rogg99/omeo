import type { MetadataRoute } from "next";

import { DEFAULT_LOCALE, isLocale, LOCALE_TAGS, LOCALES, type Locale } from "@/i18n/routing";
import { articlePath } from "@/lib/blog";
import { languageAlternates, localizedUrl } from "@/lib/seo";
import source from "@/server/data/source";
import { siteOrigin } from "@/server/env";

/** Pages publiques indexables (l'abonnement, l'invitation et la confirmation de suppression en sont exclus). */
const PAGES: { path: string; priority: number; changeFrequency: "weekly" | "monthly" }[] = [
  { path: "/", priority: 1, changeFrequency: "weekly" },
  { path: "/features", priority: 0.8, changeFrequency: "monthly" },
  { path: "/pricing", priority: 0.9, changeFrequency: "weekly" },
  { path: "/faq", priority: 0.7, changeFrequency: "weekly" },
  { path: "/blog", priority: 0.8, changeFrequency: "weekly" },
  { path: "/contact", priority: 0.5, changeFrequency: "monthly" },
  { path: "/beta", priority: 0.5, changeFrequency: "monthly" },
  { path: "/delete-account", priority: 0.3, changeFrequency: "monthly" },
  { path: "/legal/terms", priority: 0.3, changeFrequency: "monthly" },
  { path: "/legal/privacy", priority: 0.3, changeFrequency: "monthly" },
  { path: "/legal/cookies", priority: 0.2, changeFrequency: "monthly" },
  { path: "/legal/legal_notice", priority: 0.2, changeFrequency: "monthly" },
  { path: "/credits", priority: 0.1, changeFrequency: "monthly" },
];

function staticPages(): MetadataRoute.Sitemap {
  return PAGES.flatMap(({ path, priority, changeFrequency }) =>
    LOCALES.map((locale) => ({
      url: localizedUrl(siteOrigin, locale, path),
      changeFrequency,
      priority,
      alternates: { languages: languageAlternates(siteOrigin, path) },
    })),
  );
}

/** Pages des piliers (toutes les langues) et articles (langues rédigées seulement, avec leur vraie date). */
async function blogPages(): Promise<MetadataRoute.Sitemap> {
  const [pillars, articles] = await Promise.all([source.blog.pillars(DEFAULT_LOCALE), source.blog.sitemap()]);
  const pillarPages: MetadataRoute.Sitemap = pillars.ok
    ? pillars.data.flatMap((p) =>
        LOCALES.map((locale) => ({
          url: localizedUrl(siteOrigin, locale, `/blog/${p.slug}`),
          changeFrequency: "weekly" as const,
          priority: 0.6,
          alternates: { languages: languageAlternates(siteOrigin, `/blog/${p.slug}`) },
        })),
      )
    : [];
  const articlePages: MetadataRoute.Sitemap = articles.ok
    ? articles.data.flatMap((a) => {
        const written = Object.keys(a.slugs).filter((l): l is Locale => isLocale(l));
        const urlFor = (l: Locale) => localizedUrl(siteOrigin, l, articlePath(a.pillar, a.slugs[l] ?? ""));
        const languages = Object.fromEntries(written.map((l) => [LOCALE_TAGS[l], urlFor(l)]));
        return written.map((l) => ({ url: urlFor(l), lastModified: a.updated_at, priority: 0.7, alternates: { languages } }));
      })
    : [];
  return [...pillarPages, ...articlePages];
}

/**
 * Pages fixes sans lastModified : une date de déploiement, fausse, ferait ignorer le champ par Google.
 * Les articles portent leur vraie date de mise à jour.
 */
export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  if (source.demo) return [];
  return [...staticPages(), ...(await blogPages())];
}

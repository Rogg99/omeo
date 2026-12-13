import type { Metadata } from "next";

import { DEFAULT_LOCALE, isLocale, LOCALE_TAGS, type Locale } from "@/i18n/routing";
import type { BlogArticle } from "@/server/data/types";

import { localizedUrl } from "./seo";

/** Adresse d'un article, sans préfixe de langue. */
export function articlePath(pillar: string, slug: string): string {
  return `/blog/${pillar}/${slug}`;
}

/** Langues rédigées de l'article (les autres langues du site affichent le texte de repli). */
function writtenLocales(article: BlogArticle): Locale[] {
  return article.locales.filter((l): l is Locale => isLocale(l) && Boolean(article.slugs[l]));
}

/**
 * Canonique et hreflang d'un article : une adresse par langue rédigée, chacune avec son propre slug.
 * Une langue non rédigée (texte de repli) pointe sa canonique vers la version d'origine, pour ne pas
 * indexer deux fois le même texte.
 */
export function articleAlternates(origin: string, article: BlogArticle): NonNullable<Metadata["alternates"]> {
  const written = writtenLocales(article);
  const urlFor = (l: Locale) => localizedUrl(origin, l, articlePath(article.pillar.slug, article.slugs[l] ?? article.slug));
  const languages: Record<string, string> = Object.fromEntries(written.map((l) => [LOCALE_TAGS[l], urlFor(l)]));
  const fallback = written.includes(DEFAULT_LOCALE) ? DEFAULT_LOCALE : written[0];
  if (fallback) languages["x-default"] = urlFor(fallback);
  const served = isLocale(article.locale) ? article.locale : DEFAULT_LOCALE;
  return { canonical: urlFor(served), languages };
}

/** Données structurées d'un article : BlogPosting, avec ses sources citées. */
export function articleJsonLd(origin: string, locale: Locale, article: BlogArticle, image: string): Record<string, unknown> {
  const url = localizedUrl(origin, locale, articlePath(article.pillar.slug, article.slug));
  const omeo = { "@type": "Organization", name: "Omeo", url: origin, logo: { "@type": "ImageObject", url: `${origin}/icon.svg` } };
  return {
    "@context": "https://schema.org",
    "@type": "BlogPosting",
    headline: article.title,
    description: article.seo.description,
    image: [image],
    datePublished: article.published_at,
    dateModified: article.updated_at,
    inLanguage: LOCALE_TAGS[isLocale(article.locale) ? article.locale : DEFAULT_LOCALE],
    mainEntityOfPage: { "@type": "WebPage", "@id": url },
    url,
    articleSection: article.pillar.name,
    keywords: article.seo.keyword || undefined,
    wordCount: article.body.split(/\s+/).filter(Boolean).length,
    author: { "@type": "Organization", name: article.author_name, url: origin },
    ...(article.reviewed_by_name ? { reviewedBy: { "@type": "Person", name: article.reviewed_by_name } } : {}),
    publisher: omeo,
    citation: article.sources.map((s) => ({ "@type": "CreativeWork", name: s.title, url: s.url, publisher: s.publisher })),
  };
}

/** FAQPage d'un article (questions de fin d'article). */
export function articleFaqJsonLd(article: BlogArticle): Record<string, unknown> | undefined {
  if (article.faq.length === 0) return undefined;
  return {
    "@context": "https://schema.org",
    "@type": "FAQPage",
    mainEntity: article.faq.map((item) => ({
      "@type": "Question",
      name: item.question,
      acceptedAnswer: { "@type": "Answer", text: item.answer },
    })),
  };
}

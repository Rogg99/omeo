import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { BlogListing } from "@/components/blog/BlogListing";
import { JsonLd } from "@/components/JsonLd";
import { metadataLocale, pageLocale } from "@/i18n/page";
import { breadcrumbJsonLd, localizedUrl, pageMetadata } from "@/lib/seo";
import source from "@/server/data/source";
import { siteOrigin } from "@/server/env";

const PAGE_SIZE = 13; // 1 article mis en avant + 4 rangées de 3

export async function generateMetadata({ params, searchParams }: PageProps<"/[locale]/blog">): Promise<Metadata> {
  const locale = await metadataLocale(params);
  if (!locale) return {};
  const t = await getTranslations({ locale, namespace: "web.meta" });
  // Pages suivantes : suivies, mais non indexées (contenu déjà couvert par les articles et les piliers)
  const paged = Boolean((await searchParams).cursor);
  const meta = pageMetadata({ origin: siteOrigin, locale, path: "/blog", title: t("blog_title"), description: t("blog_description"), noindex: paged });
  return { ...meta, alternates: { ...meta.alternates, types: { "application/rss+xml": localizedUrl(siteOrigin, locale, "/blog/rss.xml") } } };
}

/** Accueil du blog : derniers articles, filtres par pilier. */
export default async function BlogPage({ params, searchParams }: PageProps<"/[locale]/blog">) {
  const locale = await pageLocale(params);
  const raw = (await searchParams).cursor;
  const cursor = typeof raw === "string" ? raw : undefined;
  const [t, pillars, page] = await Promise.all([
    getTranslations("web"),
    source.blog.pillars(locale),
    source.blog.articles(locale, { cursor, limit: PAGE_SIZE }),
  ]);
  const articles = page.ok ? page.data.results : [];
  const next = page.ok ? page.data.next_cursor : null;

  return (
    <>
      <header className="page-head narrow center">
        <p className="eyebrow">{t("blog.eyebrow")}</p>
        <h1 className="h1 mt16">{t("blog.title")}</h1>
        <p className="lead mt16">{t("blog.lead")}</p>
      </header>
      <div className="wrap" style={{ paddingBlockEnd: "var(--section)" }}>
        {page.ok ? (
          <BlogListing
            locale={locale}
            pillars={pillars.ok ? pillars.data : []}
            articles={articles}
            featureFirst={!cursor}
            nextHref={next ? `/${locale}/blog?cursor=${encodeURIComponent(next)}` : undefined}
          />
        ) : (
          <p className="note info">{t("blog.unavailable")}</p>
        )}
      </div>
      <JsonLd
        data={breadcrumbJsonLd(siteOrigin, locale, [
          { name: "Omeo", path: "/" },
          { name: t("nav.blog"), path: "/blog" },
        ])}
      />
    </>
  );
}

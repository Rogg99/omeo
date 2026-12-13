import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { BlogListing } from "@/components/blog/BlogListing";
import { JsonLd } from "@/components/JsonLd";
import { metadataLocale, pageLocale } from "@/i18n/page";
import { breadcrumbJsonLd, pageMetadata } from "@/lib/seo";
import source from "@/server/data/source";
import { siteOrigin } from "@/server/env";

const PAGE_SIZE = 12;

export async function generateMetadata({ params, searchParams }: PageProps<"/[locale]/blog/[pillar]">): Promise<Metadata> {
  const locale = await metadataLocale(params);
  if (!locale) return {};
  const { pillar: slug } = await params;
  const pillars = await source.blog.pillars(locale);
  const pillar = pillars.ok ? pillars.data.find((p) => p.slug === slug) : undefined;
  if (!pillar) return {};
  const t = await getTranslations({ locale, namespace: "web.meta" });
  const paged = Boolean((await searchParams).cursor);
  return pageMetadata({
    origin: siteOrigin,
    locale,
    path: `/blog/${pillar.slug}`,
    title: t("blog_pillar_title", { pillar: pillar.name }),
    description: pillar.description,
    noindex: paged,
  });
}

/** Page centrale d'un pilier : sa description et tous ses articles (maillage interne). */
export default async function PillarPage({ params, searchParams }: PageProps<"/[locale]/blog/[pillar]">) {
  const locale = await pageLocale(params);
  const { pillar: slug } = await params;
  const raw = (await searchParams).cursor;
  const cursor = typeof raw === "string" ? raw : undefined;
  const [t, pillars, page] = await Promise.all([
    getTranslations("web"),
    source.blog.pillars(locale),
    source.blog.articles(locale, { pillar: slug, cursor, limit: PAGE_SIZE }),
  ]);
  if (!pillars.ok) {
    return <p className="note info wrap mt48">{t("blog.unavailable")}</p>;
  }
  const pillar = pillars.data.find((p) => p.slug === slug);
  if (!pillar) notFound();
  const next = page.ok ? page.data.next_cursor : null;

  return (
    <>
      <header className="page-head narrow center">
        <p className="eyebrow">
          <a href={`/${locale}/blog`}>{t("nav.blog")}</a>
        </p>
        <h1 className="h1 mt16">{pillar.name}</h1>
        <p className="lead mt16">{pillar.description}</p>
      </header>
      <div className="wrap" style={{ paddingBlockEnd: "var(--section)" }}>
        <BlogListing
          locale={locale}
          pillars={pillars.data}
          current={pillar.slug}
          articles={page.ok ? page.data.results : []}
          nextHref={next ? `/${locale}/blog/${pillar.slug}?cursor=${encodeURIComponent(next)}` : undefined}
        />
      </div>
      <JsonLd
        data={breadcrumbJsonLd(siteOrigin, locale, [
          { name: "Omeo", path: "/" },
          { name: t("nav.blog"), path: "/blog" },
          { name: pillar.name, path: `/blog/${pillar.slug}` },
        ])}
      />
    </>
  );
}

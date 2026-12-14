import type { Metadata } from "next";
import { notFound, permanentRedirect } from "next/navigation";
import type { CSSProperties } from "react";
import { NextIntlClientProvider } from "next-intl";
import { getFormatter, getMessages, getTranslations } from "next-intl/server";

import { ArticleCard } from "@/components/blog/ArticleCard";
import { ArticleSocial } from "@/components/blog/ArticleSocial";
import { BlogCover } from "@/components/blog/BlogCover";
import { Icon } from "@/components/icons/Icon";
import { JsonLd } from "@/components/JsonLd";
import { headingsOf, Markdown } from "@/components/Markdown";
import { metadataLocale, pageLocale } from "@/i18n/page";
import { LOCALE_TAGS, type Locale } from "@/i18n/routing";
import { articleAlternates, articleFaqJsonLd, articleJsonLd, articlePath } from "@/lib/blog";
import { breadcrumbJsonLd, INDEXABLE_ROBOTS, localizedUrl } from "@/lib/seo";
import source from "@/server/data/source";
import type { BlogArticle } from "@/server/data/types";
import { siteOrigin } from "@/server/env";

type Props = PageProps<"/[locale]/blog/[pillar]/[slug]">;

async function load(locale: Locale, slug: string): Promise<BlogArticle | undefined> {
  const result = await source.blog.article(locale, slug);
  if (result.ok) return result.data;
  if (result.problem.status === 404) return undefined;
  throw new Error(`blog article: ${result.problem.code}`);
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const locale = await metadataLocale(params);
  if (!locale) return {};
  const { slug } = await params;
  const article = await load(locale, slug);
  if (!article) return {};
  const alternates = articleAlternates(siteOrigin, article);
  return {
    title: article.seo.title,
    description: article.seo.description,
    alternates,
    robots: INDEXABLE_ROBOTS,
    openGraph: {
      type: "article",
      url: localizedUrl(siteOrigin, locale, articlePath(article.pillar.slug, article.slug)),
      title: article.seo.title,
      description: article.seo.description,
      siteName: "Omeo",
      locale: LOCALE_TAGS[locale].replace("-", "_"),
      publishedTime: article.published_at,
      modifiedTime: article.updated_at,
      section: article.pillar.name,
      tags: article.seo.keyword ? [article.seo.keyword] : undefined,
    },
    twitter: { card: "summary_large_image", title: article.seo.title, description: article.seo.description },
  };
}

/** Article du blog : texte, points clés, citations, FAQ, sources, articles liés et données structurées. */
export default async function ArticlePage({ params }: Props) {
  const locale = await pageLocale(params);
  const { pillar, slug } = await params;
  const article = await load(locale, slug);
  if (!article) notFound();
  // Une seule adresse par langue : bon pilier, slug de la langue servie
  if (article.pillar.slug !== pillar || article.slug !== slug) {
    permanentRedirect(`/${locale}${articlePath(article.pillar.slug, article.slug)}`);
  }

  const [t, format, messages] = await Promise.all([getTranslations("web"), getFormatter(), getMessages()]);
  const headings = headingsOf(article.body);
  const contentLang = article.locale !== locale ? article.locale : undefined;
  const path = articlePath(article.pillar.slug, article.slug);
  const ogImage = `${localizedUrl(siteOrigin, locale, path)}/opengraph-image`;
  const faqLd = articleFaqJsonLd(article);
  const published = format.dateTime(new Date(article.published_at), { dateStyle: "long" });
  const updated = article.updated_at.slice(0, 10) !== article.published_at.slice(0, 10);
  // Seuls les textes des commentaires partent au navigateur avec l'îlot.
  const socialMessages = {
    web: { blog: { social: ((messages.web as Record<string, unknown>).blog as Record<string, unknown>).social } },
  } as typeof messages;
  const loginHref = `/${locale}/subscription/login?next=${encodeURIComponent(`/${locale}${path}#comments`)}`;

  return (
    <>
      <div className="wrap" style={{ paddingBlockStart: "var(--space-12)" }}>
        <nav aria-label={t("blog.breadcrumb")} className="small muted breadcrumb">
          <a href={`/${locale}/blog`}>{t("nav.blog")}</a>
          <span aria-hidden="true"> / </span>
          <a href={`/${locale}/blog/${article.pillar.slug}`}>{article.pillar.name}</a>
        </nav>
        <header className="article-head" lang={contentLang}>
          <span className="pillar-tag" style={{ "--pillar": article.pillar.color } as CSSProperties}>
            {article.pillar.name}
          </span>
          <h1 className="h1 mt16">{article.title}</h1>
          <p className="lead mt16">{article.excerpt}</p>
          <p className="small muted mt16">
            {t("blog.by", { author: article.author_name })}
            {" · "}
            <time dateTime={article.published_at}>{published}</time>
            {updated ? (
              <>
                {" · "}
                {t("blog.updated", { date: format.dateTime(new Date(article.updated_at), { dateStyle: "long" }) })}
              </>
            ) : null}
            {" · "}
            {t("blog.reading_time", { minutes: article.reading_minutes })}
          </p>
          {article.reviewed_by_name ? <p className="small muted mt8">{t("blog.reviewed_by", { name: article.reviewed_by_name })}</p> : null}
        </header>
        {contentLang ? <p className="note info mt24">{t("blog.fallback_language")}</p> : null}
        <div className="mt32">
          <BlogCover article={article} sizes="(max-width: 1200px) 100vw, 1200px" priority large />
          {article.cover_credit ? (
            <p className="small muted mt8">
              <a href={article.cover_credit.url} rel="noopener noreferrer nofollow" target="_blank">
                {t("blog.photo_credit", { name: article.cover_credit.name })}
              </a>
            </p>
          ) : null}
        </div>
      </div>

      <div className="wrap legal-layout" style={{ paddingBlock: "var(--space-12) var(--section)" }}>
        {headings.length > 1 ? (
          <aside className="toc hide-m" aria-label={t("blog.contents")}>
            <nav aria-label={t("blog.contents")}>
              <p className="eyebrow">{t("blog.contents")}</p>
              {headings.map((h) => (
                <a key={h.id} href={`#${h.id}`}>
                  {h.title}
                </a>
              ))}
            </nav>
          </aside>
        ) : (
          <div />
        )}

        <article lang={contentLang}>
          {article.key_points.length > 0 ? (
            <aside className="card soft key-points" aria-labelledby="key-points">
              <h2 id="key-points" className="h3">
                {t("blog.key_points")}
              </h2>
              <ul className="key-list mt16">
                {article.key_points.map((point) => (
                  <li key={point}>
                    <Icon name="check" />
                    <span>{point}</span>
                  </li>
                ))}
              </ul>
            </aside>
          ) : null}

          {article.quotes.map((q) => (
            <figure key={q.text} className="blog-quote mt32">
              <blockquote cite={q.source_url}>
                <p>{q.text}</p>
              </blockquote>
              <figcaption className="small muted">
                {"- "}
                <a href={q.source_url} rel="noopener noreferrer" target="_blank">
                  {q.author}
                </a>
              </figcaption>
            </figure>
          ))}

          <div className="prose mt32">
            <Markdown headingIds gfm locale={locale}>
              {article.body}
            </Markdown>
          </div>

          {article.faq.length > 0 ? (
            <section aria-labelledby="faq" className="mt48">
              <h2 id="faq" className="h3">
                {t("blog.faq")}
              </h2>
              <div className="mt16">
                {article.faq.map((item) => (
                  <details key={item.question} className="qa">
                    <summary>
                      <span>{item.question}</span>
                      <Icon name="plus" />
                    </summary>
                    <div className="answer">
                      <p>{item.answer}</p>
                    </div>
                  </details>
                ))}
              </div>
            </section>
          ) : null}

          {article.sources.length > 0 ? (
            <section aria-labelledby="sources" className="mt48">
              <h2 id="sources" className="h3">
                {t("blog.sources")}
              </h2>
              <ol className="blog-sources mt16 small">
                {article.sources.map((s) => (
                  <li key={s.url}>
                    <a href={s.url} rel="noopener noreferrer" target="_blank" lang="en">
                      {s.title}
                    </a>
                    <span className="muted">
                      {" - "}
                      {s.publisher}
                      {s.year ? `, ${s.year}` : ""}
                    </span>
                  </li>
                ))}
              </ol>
            </section>
          ) : null}

          <p className="note warn mt48">
            <Icon name="info" />
            <span>{t("blog.disclaimer")}</span>
          </p>

          <div className="card brand center mt48">
            <h2 className="h3">{t("blog.cta_title")}</h2>
            <p className="mt8 on-brand">{t("blog.cta_lead")}</p>
            <a className="btn mt24" href={`/${locale}/#download`}>
              {t("nav.download")}
            </a>
          </div>

          <div lang={contentLang ? locale : undefined}>
            <NextIntlClientProvider messages={socialMessages}>
              <ArticleSocial slug={article.slug} loginHref={loginHref} likesCount={article.likes_count} />
            </NextIntlClientProvider>
          </div>
        </article>
      </div>

      {article.related.length > 0 ? (
        <section className="section soft" aria-labelledby="related">
          <div className="wrap">
            <h2 id="related" className="h2">
              {t("blog.related")}
            </h2>
            <div className="grid g3 mt32">
              {article.related.map((r) => (
                <ArticleCard key={r.id} article={r} locale={locale} />
              ))}
            </div>
          </div>
        </section>
      ) : null}

      <JsonLd data={articleJsonLd(siteOrigin, locale, article, ogImage)} />
      {faqLd ? <JsonLd data={faqLd} /> : null}
      <JsonLd
        data={breadcrumbJsonLd(siteOrigin, locale, [
          { name: "Omeo", path: "/" },
          { name: t("nav.blog"), path: "/blog" },
          { name: article.pillar.name, path: `/blog/${article.pillar.slug}` },
          { name: article.title, path },
        ])}
      />
    </>
  );
}

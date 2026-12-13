import type { CSSProperties } from "react";
import { getTranslations } from "next-intl/server";

import type { BlogArticleSummary, BlogPillar } from "@/server/data/types";

import { ArticleCard } from "./ArticleCard";

type BlogListingProps = {
  locale: string;
  pillars: BlogPillar[];
  current?: string;
  articles: BlogArticleSummary[];
  nextHref?: string;
  /** Premier article mis en avant (accueil du blog, première page). */
  featureFirst?: boolean;
};

/** Filtres par pilier (liens indexables) et grille d'articles, avec lien vers la page suivante. */
export async function BlogListing({ locale, pillars, current, articles, nextHref, featureFirst = false }: BlogListingProps) {
  const t = await getTranslations("web.blog");
  const [first, ...rest] = articles;
  const featured = featureFirst ? first : undefined;
  const grid = featured ? rest : articles;
  return (
    <>
      <nav aria-label={t("pillars")} className="chips">
        <a className={current ? "chip" : "chip on"} href={`/${locale}/blog`} aria-current={current ? undefined : "page"}>
          {t("all")}
        </a>
        {pillars.map((p) => (
          <a
            key={p.slug}
            className={p.slug === current ? "chip on" : "chip"}
            href={`/${locale}/blog/${p.slug}`}
            aria-current={p.slug === current ? "page" : undefined}
            style={{ "--pillar": p.color } as CSSProperties}
          >
            <span className="pillar-dot" aria-hidden="true" />
            {p.name}
          </a>
        ))}
      </nav>
      {articles.length === 0 ? (
        <p className="note info mt32">{t("empty")}</p>
      ) : (
        <>
          {featured ? (
            <div className="mt32">
              <ArticleCard article={featured} locale={locale} featured />
            </div>
          ) : null}
          {grid.length > 0 ? (
            <div className="grid g3 mt32">
              {grid.map((a) => (
                <ArticleCard key={a.id} article={a} locale={locale} />
              ))}
            </div>
          ) : null}
        </>
      )}
      {nextHref ? (
        <div className="center mt48">
          <a className="btn ghost" href={nextHref} rel="next">
            {t("older")}
          </a>
        </div>
      ) : null}
    </>
  );
}

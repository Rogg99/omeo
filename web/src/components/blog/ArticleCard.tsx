import type { CSSProperties } from "react";
import { getFormatter, getTranslations } from "next-intl/server";

import { articlePath } from "@/lib/blog";
import type { BlogArticleSummary } from "@/server/data/types";

import { BlogCover } from "./BlogCover";

/** Carte d'article (liste, page de pilier, articles liés). Toute la carte est cliquable. */
export async function ArticleCard({ article, locale, featured = false }: { article: BlogArticleSummary; locale: string; featured?: boolean }) {
  const [t, format] = await Promise.all([getTranslations("web.blog"), getFormatter()]);
  const href = `/${locale}${articlePath(article.pillar.slug, article.slug)}`;
  const Heading = featured ? "h2" : "h3";
  return (
    <article className={featured ? "blog-card featured" : "blog-card"}>
      <BlogCover article={article} sizes={featured ? "(max-width: 900px) 100vw, 640px" : "(max-width: 900px) 100vw, 400px"} priority={featured} />
      <div className="blog-card-body">
        <span className="pillar-tag" style={{ "--pillar": article.pillar.color } as CSSProperties}>
          {article.pillar.name}
        </span>
        <Heading className={featured ? "h2 mt8" : "h3 mt8"}>
          <a href={href} className="blog-card-link" lang={article.locale === locale ? undefined : article.locale}>
            {article.title}
          </a>
        </Heading>
        <p className="muted mt8">{article.excerpt}</p>
        <p className="small faint mt16">
          <time dateTime={article.published_at}>{format.dateTime(new Date(article.published_at), { dateStyle: "medium" })}</time>
          {" · "}
          {t("reading_time", { minutes: article.reading_minutes })}
        </p>
      </div>
    </article>
  );
}

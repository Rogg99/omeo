import Image from "next/image";
import type { CSSProperties } from "react";

import type { BlogArticleSummary } from "@/server/data/types";

type BlogCoverProps = {
  article: Pick<BlogArticleSummary, "cover" | "cover_alt" | "pillar">;
  sizes: string;
  priority?: boolean;
  large?: boolean;
};

/**
 * Couverture d'un article : l'image publiée, ou à défaut un aplat à la couleur du pilier (dimensions
 * réservées dans les deux cas : aucun décalage de mise en page). L'image de repli est décorative.
 */
export function BlogCover({ article, sizes, priority = false, large = false }: BlogCoverProps) {
  const style = { "--pillar": article.pillar.color } as CSSProperties;
  return (
    <div className={large ? "blog-cover large" : "blog-cover"} style={style}>
      {article.cover ? (
        <Image src={article.cover.url} alt={article.cover_alt} fill sizes={sizes} priority={priority} unoptimized />
      ) : (
        <span className="blog-cover-mark" aria-hidden="true">
          {article.pillar.name}
        </span>
      )}
    </div>
  );
}

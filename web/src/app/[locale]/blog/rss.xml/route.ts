import { getTranslations } from "next-intl/server";

import { isLocale } from "@/i18n/routing";
import { articlePath } from "@/lib/blog";
import { localizedUrl } from "@/lib/seo";
import source from "@/server/data/source";
import { siteOrigin } from "@/server/env";

const ITEMS = 20;

function escapeXml(value: string): string {
  return value.replace(/[<>&'"]/g, (c) => ({ "<": "&lt;", ">": "&gt;", "&": "&amp;", "'": "&apos;", '"': "&quot;" })[c] ?? c);
}

/** Flux RSS 2.0 des derniers articles, par langue (/fr/blog/rss.xml). */
export async function GET(_request: Request, { params }: RouteContext<"/[locale]/blog/rss.xml">) {
  const { locale } = await params;
  if (!isLocale(locale)) return new Response(null, { status: 404 });
  const [t, page] = await Promise.all([getTranslations({ locale, namespace: "web.meta" }), source.blog.articles(locale, { limit: ITEMS })]);
  if (!page.ok) return new Response(null, { status: 503, headers: { "Retry-After": "300" } });

  const home = localizedUrl(siteOrigin, locale, "/blog");
  const items = page.data.results
    .map((a) => {
      const url = localizedUrl(siteOrigin, locale, articlePath(a.pillar.slug, a.slug));
      return [
        "<item>",
        `<title>${escapeXml(a.title)}</title>`,
        `<link>${escapeXml(url)}</link>`,
        `<guid isPermaLink="false">${a.id}</guid>`,
        `<pubDate>${new Date(a.published_at).toUTCString()}</pubDate>`,
        `<category>${escapeXml(a.pillar.name)}</category>`,
        `<description>${escapeXml(a.excerpt)}</description>`,
        "</item>",
      ].join("");
    })
    .join("\n");

  const xml = `<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">
<channel>
<title>${escapeXml(t("blog_title"))}</title>
<link>${escapeXml(home)}</link>
<description>${escapeXml(t("blog_description"))}</description>
<language>${locale}</language>
<atom:link href="${escapeXml(`${home}/rss.xml`)}" rel="self" type="application/rss+xml"/>
${items}
</channel>
</rss>`;
  return new Response(xml, {
    headers: { "Content-Type": "application/rss+xml; charset=utf-8", "Cache-Control": "public, max-age=600, s-maxage=600" },
  });
}

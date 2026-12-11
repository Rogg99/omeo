import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { PageHeader } from "@/components/ui/PageHeader";
import { Tag } from "@/components/ui/Tags";
import type { ContentType } from "@/lib/content-types";
import { formatNumber } from "@/lib/format";
import { LOCALES, type Locale } from "@/lib/locales";
import { load, requirePermission } from "@/server/auth";
import source from "@/server/data/source";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin.nav"))("translations") };
}

/**
 * Couverture des traductions par type de contenu et par langue (calculée par l'API). Chaque case
 * ouvre la liste des contenus auxquels il manque cette langue.
 */
export default async function TranslationsPage() {
  const { ctx } = await requirePermission("content.view");
  const [coverage, t, tc] = await Promise.all([
    load(source.content.coverage(ctx)),
    getTranslations("admin.translations"),
    getTranslations("admin.content"),
  ]);

  const types = [...new Set(coverage.map((c) => c.type))] as ContentType[];
  const locales = LOCALES.filter((l) => coverage.some((c) => c.locale === l));
  const cell = (type: ContentType, locale: Locale) => coverage.find((c) => c.type === type && c.locale === locale);

  return (
    <div className="page">
      <PageHeader title={t("title")} subtitle={t("subtitle")} />
      <div className="tbl-wrap">
        <div className="tbl-scroll">
          <table>
            <caption className="sr-only">{t("title")}</caption>
            <thead>
              <tr>
                <th>{t("col_type")}</th>
                {locales.map((l) => (
                  <th key={l} className="num">
                    {l.toUpperCase()}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {types.map((type) => (
                <tr key={type}>
                  <th scope="row">
                    <Link href={`/content/${type}`} className="row-link">
                      {tc(`type_${type}`)}
                    </Link>
                  </th>
                  {locales.map((locale) => {
                    const c = cell(type, locale);
                    if (!c || c.total === 0) {
                      return (
                        <td key={locale} className="num faint">
                          —
                        </td>
                      );
                    }
                    const label = `${formatNumber(c.percent ?? 0, 1)} %`;
                    return (
                      <td key={locale} className="num">
                        {c.missing === 0 ? (
                          <Tag tone="green">{label}</Tag>
                        ) : (
                          <Link
                            href={`/content/${type}?missing_locale=${locale}`}
                            className="row-link"
                            title={t("missing", { count: c.missing, total: c.total })}
                          >
                            <Tag tone={(c.percent ?? 0) < 50 ? "red" : "amber"}>{label}</Tag>
                          </Link>
                        )}
                      </td>
                    );
                  })}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
      <p className="faint small mt1">{t("legend")}</p>
    </div>
  );
}

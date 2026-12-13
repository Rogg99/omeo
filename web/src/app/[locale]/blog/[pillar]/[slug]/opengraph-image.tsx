import { ImageResponse } from "next/og";

import { DEFAULT_LOCALE, isLocale } from "@/i18n/routing";
import { OG_COLORS, OG_SIZE, OgLogo, ogFonts, ogLocale } from "@/lib/og";
import source from "@/server/data/source";

export const size = OG_SIZE;
export const contentType = "image/png";
export const alt = "Omeo";

/** Image de partage d'un article : pilier, titre et logo (texte en anglais pour les écritures non latines). */
export default async function OpenGraphImage({ params }: { params: Promise<{ locale: string; slug: string }> }) {
  const { locale: raw, slug } = await params;
  const locale = ogLocale(isLocale(raw) ? raw : DEFAULT_LOCALE);
  const result = await source.blog.article(locale, slug);
  const title = result.ok ? result.data.title : "Omeo";
  const pillar = result.ok ? result.data.pillar : undefined;
  return new ImageResponse(
    (
      <div style={{ width: "100%", height: "100%", display: "flex", flexDirection: "column", justifyContent: "space-between", padding: 80, background: OG_COLORS.cream, color: OG_COLORS.ink, fontFamily: "Space Grotesk", borderTop: `24px solid ${pillar?.color ?? OG_COLORS.brand}` }}>
        <div style={{ display: "flex", alignItems: "center", gap: 16 }}>
          {pillar ? (
            <div style={{ display: "flex", fontSize: 30, color: OG_COLORS.cream, background: pillar.color, borderRadius: 999, padding: "10px 28px" }}>{pillar.name}</div>
          ) : null}
        </div>
        <div style={{ display: "flex", fontSize: title.length > 60 ? 64 : 76, lineHeight: 1.05, letterSpacing: -2 }}>{title}</div>
        <OgLogo color={OG_COLORS.brand} />
      </div>
    ),
    { ...OG_SIZE, fonts: await ogFonts() },
  );
}

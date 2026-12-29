import Link from "next/link";
import { getTranslations } from "next-intl/server";

const TABS = [
  ["", "tab_overview"],
  ["/studio", "tab_studio"],
  ["/publications", "tab_publications"],
  ["/ads", "tab_ads"],
  ["/retention", "tab_retention"],
  ["/listening", "tab_listening"],
] as const;

/** Sous-navigation du moteur marketing ; l'onglet courant est signalé aux lecteurs d'écran. */
export async function MarketingTabs({ current }: { current: (typeof TABS)[number][0] }) {
  const t = await getTranslations("admin.marketing");
  return (
    <nav className="r" aria-label={t("title")} style={{ marginBottom: 16, flexWrap: "wrap" }}>
      {TABS.map(([path, label]) => (
        <Link
          key={label}
          href={`/marketing${path}`}
          className={path === current ? "btn" : "btn ghost"}
          aria-current={path === current ? "page" : undefined}
        >
          {t(label)}
        </Link>
      ))}
    </nav>
  );
}

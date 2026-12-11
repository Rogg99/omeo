import "../globals.css";

import type { Metadata, Viewport } from "next";
import { headers } from "next/headers";
import { notFound } from "next/navigation";
import { NextIntlClientProvider } from "next-intl";
import { getMessages, getTranslations, setRequestLocale } from "next-intl/server";

import { JsonLd } from "@/components/JsonLd";
import { CookieConsent } from "@/components/layout/CookieConsent";
import { Footer } from "@/components/layout/Footer";
import { Header } from "@/components/layout/Header";
import { direction, isLocale, LOCALES } from "@/i18n/routing";
import { breadcrumbJsonLd, INDEXABLE_ROBOTS, localizedUrl, pageMetadata } from "@/lib/seo";
import source from "@/server/data/source";
import { env, siteOrigin } from "@/server/env";

import { arabic, body, display } from "../fonts";

/**
 * Mise en page racine, par langue. La CSP à nonce impose un rendu à la requête : la page attend le
 * serveur (instant = false) ; les contenus de l'API restent en cache (`use cache`, 10 min + tags).
 */
export const instant = false;

/** Paramètre racine : une valeur par langue (exigé par Next pour un segment racine dynamique). */
export function generateStaticParams() {
  return LOCALES.map((locale) => ({ locale }));
}

/** Pages ayant un fil d'Ariane structuré (Omeo › page), avec la clé de leur titre dans web.meta. */
const BREADCRUMBS: Record<string, string> = {
  "/features": "features_title",
  "/pricing": "pricing_title",
  "/faq": "faq_title",
  "/contact": "contact_title",
  "/credits": "credits_title",
  "/delete-account": "deletion_title",
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  // Couleurs de la barre du navigateur : --cream-50 et --bg-elev sombre (les métadonnées exigent une valeur)
  themeColor: [
    { media: "(prefers-color-scheme: light)", color: "#fbf8f2" },
    { media: "(prefers-color-scheme: dark)", color: "#171613" },
  ],
};

export async function generateMetadata({ params }: LayoutProps<"/[locale]">): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) return {};
  const t = await getTranslations({ locale, namespace: "web.meta" });
  return {
    metadataBase: new URL(siteOrigin),
    applicationName: "Omeo",
    title: { default: t("default_title"), template: t("title_template", { page: "%s" }) },
    ...pageMetadata({
      origin: siteOrigin,
      locale,
      path: "/",
      title: t("default_title"),
      description: t("default_description"),
      absoluteTitle: true,
    }),
    keywords: t("keywords"),
    category: "health",
    formatDetection: { telephone: false, email: false, address: false },
    // Pas d'indexation des environnements de démonstration
    robots: source.demo ? { index: false, follow: false } : INDEXABLE_ROBOTS,
  };
}

export default async function LocaleLayout({ children, params }: LayoutProps<"/[locale]">) {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();
  setRequestLocale(locale);
  // Lecture du nonce de la CSP : chaque page est rendue à la requête (une page statique n'aurait
  // pas de nonce et ses scripts seraient bloqués). Les données restent en cache ('use cache').
  const requestHeaders = await headers();
  const [t, messages] = await Promise.all([getTranslations("web"), getMessages()]);
  // Seuls les textes de la page d'erreur (composant client) partent au navigateur.
  const clientMessages = {
    web: { error: (messages.web as Record<string, unknown>).error },
    common: { action: (messages.common as Record<string, unknown>).action },
  } as typeof messages;
  const fonts = [display.variable, body.variable, locale === "ar" ? arabic.variable : ""].join(" ");
  const pagePath = (requestHeaders.get("x-pathname") ?? "").replace(/^\/[^/]+/, "").replace(/\/$/, "");
  const crumbKey = BREADCRUMBS[pagePath];
  const analytics = env.ANALYTICS_PROVIDER === "none" ? undefined : env.ANALYTICS_PROVIDER;

  return (
    // Extensions de navigateur (émulateurs, traducteurs) : elles ajoutent des attributs à <html>
    // avant l'hydratation. Ne masque que les attributs de cette balise, pas ceux des enfants.
    <html lang={locale} dir={direction(locale)} className={fonts} suppressHydrationWarning>
      <body>
        <NextIntlClientProvider messages={clientMessages}>
          <a className="skip" href="#main">
            {t("a11y.skip_to_content")}
          </a>
          {source.demo ? (
            <p className="demo-banner" role="note">
              {t("mock.banner")}
            </p>
          ) : null}
          <Header />
          <main id="main" tabIndex={-1}>
            {children}
          </main>
          <Footer />
          {analytics ? (
            <CookieConsent
              analytics={{ provider: analytics, siteId: env.ANALYTICS_SITE_ID, domain: new URL(siteOrigin).hostname }}
              labels={{
                title: t("cookie.title"),
                body: t("cookie.body"),
                accept: t("cookie.accept"),
                refuse: t("cookie.refuse"),
                more: t("cookie.customize"),
              }}
            />
          ) : null}
        </NextIntlClientProvider>
        <JsonLd
          data={[
            {
              "@context": "https://schema.org",
              "@type": "Organization",
              "@id": `${siteOrigin}/#organization`,
              name: "Omeo",
              url: siteOrigin,
              logo: `${siteOrigin}/icon.svg`,
              description: t("meta.org_description"),
            },
            {
              "@context": "https://schema.org",
              "@type": "WebSite",
              "@id": `${siteOrigin}/#website`,
              name: "Omeo",
              url: localizedUrl(siteOrigin, locale, "/"),
              inLanguage: locale,
              description: t("meta.default_description"),
              publisher: { "@id": `${siteOrigin}/#organization` },
            },
          ]}
        />
        {crumbKey ? (
          <JsonLd
            data={breadcrumbJsonLd(siteOrigin, locale, [
              { name: "Omeo", path: "/" },
              { name: t(`meta.${crumbKey}` as "meta.faq_title"), path: pagePath },
            ])}
          />
        ) : null}
      </body>
    </html>
  );
}

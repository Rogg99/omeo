import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { AppScreen, type ScreenName } from "@/components/AppScreen";
import { FaqItems } from "@/components/FaqList";
import { HomeMotion } from "@/components/HomeMotion";
import { Icon } from "@/components/icons/Icon";
import type { IconName } from "@/components/icons/paths";
import { JsonLd } from "@/components/JsonLd";
import { Photo } from "@/components/Photo";
import { PlanCards } from "@/components/PlanCards";
import { QrCode } from "@/components/QrCode";
import { StoreButtons, storeUrls } from "@/components/StoreButtons";
import { Link } from "@/i18n/navigation";
import { LOCALES } from "@/i18n/routing";
import { metadataLocale, pageLocale } from "@/i18n/page";
import { rich, richOnBrand } from "@/i18n/rich";
import { pageMetadata } from "@/lib/seo";
import source from "@/server/data/source";
import { siteOrigin } from "@/server/env";
import { appStoreUrl, playStoreUrl } from "@/server/stores";

export async function generateMetadata({ params }: PageProps<"/[locale]">): Promise<Metadata> {
  const locale = await metadataLocale(params);
  if (!locale) return {};
  const t = await getTranslations({ locale, namespace: "web.meta" });
  return pageMetadata({ origin: siteOrigin, locale, path: "/", title: t("default_title"), description: t("default_description"), absoluteTitle: true });
}

const CITIES = ["Dakar", "Abidjan", "Yaoundé", "Douala", "Lomé", "Cotonou", "Paris"];

export default async function HomePage({ params }: PageProps<"/[locale]">) {
  const locale = await pageLocale(params);
  const [t, plans, faq, urls] = await Promise.all([getTranslations("web"), source.content.plans(locale), source.content.faq(locale), storeUrls(locale)]);
  const downloadUrls = [playStoreUrl(urls), appStoreUrl(urls)].filter((u): u is string => Boolean(u));
  const faqItems = faq.ok ? faq.data.flatMap((c) => c.items).slice(0, 4) : [];

  const tiles: { tone: "dark" | "light" | "black"; key: string; screen: ScreenName }[] = [
    { tone: "dark", key: "tile1", screen: "photo" },
    { tone: "light", key: "tile2", screen: "portions" },
    { tone: "black", key: "tile3", screen: "journal" },
    { tone: "light", key: "tile4", screen: "progress" },
    { tone: "dark", key: "tile5", screen: "sport" },
    { tone: "black", key: "tile6", screen: "challenge" },
  ];

  const sportItems: [IconName, string][] = [
    ["footprints", t("home.sport_item1")],
    ["pulse", t("home.sport_item2")],
    ["dumbbell", t("home.sport_item3")],
  ];

  return (
    <>
      <section className="hero" aria-labelledby="hero-title">
        <div className="aura" aria-hidden="true">
          <i />
          <i />
          <i />
        </div>
        <div className="wrap">
          <div className="copy">
            <h1 id="hero-title" className="h1">
              {t.rich("hero.title_rich", richOnBrand)}
            </h1>
            <p className="lead mt24" style={{ maxInlineSize: 520 }}>
              {t("home.hero_lead")}
            </p>
            <div className="row wrapf mt32" id="download" style={{ scrollMarginBlockStart: 96 }}>
              <StoreButtons />
              <div className="row hide-m" style={{ marginInlineStart: "var(--space-3)" }}>
                <QrCode />
                <span className="small hero-note" style={{ maxInlineSize: 110 }}>
                  {t("store.qr_hint")}
                </span>
              </div>
            </div>
            <p className="small mt24 hero-note">{t("home.hero_note")}</p>
          </div>
          <div className="stage" role="img" aria-label={t("home.phone_alt")}>
            <div className="rig">
              <AppScreen name="portions" className="side l" sizes="250px" />
              <AppScreen name="balance" className="side r" sizes="250px" />
              <AppScreen name="home" className="main" sizes="(max-width: 900px) 230px, 290px" priority />
            </div>
          </div>
        </div>
      </section>

      <section className="section tight" style={{ paddingBlockStart: 150 }}>
        <div className="wrap">
          <p className="center small faint">{t("home.proof")}</p>
          <div className="marquee mt16">
            <ul className="track">
              {[...CITIES, ...CITIES].map((city, i) => (
                <li key={i} aria-hidden={i >= CITIES.length || undefined}>
                  {city}
                </li>
              ))}
            </ul>
          </div>
        </div>
      </section>

      <section className="section" style={{ paddingBlockStart: "var(--space-10)" }} aria-labelledby="how-title">
        <div className="wrap">
          <p className="eyebrow">{t("home.how_eyebrow")}</p>
          <h2 id="how-title" className="h2 mt16 reveal" style={{ maxInlineSize: 720 }}>
            {t.rich("home.how_title", rich)}
          </h2>
          <div className="board mt48">
            {tiles.map((tile, i) => (
              <article key={tile.key} className={`tile tilt reveal ${tile.tone}`}>
                <span className="num">{t("home.tile_count", { n: String(i + 1).padStart(2, "0") })}</span>
                <h3>{t.rich(`home.${tile.key}_title` as "home.tile1_title", tile.tone === "light" ? rich : richOnBrand)}</h3>
                <p>{t(`home.${tile.key}_body` as "home.tile1_body")}</p>
                <div className="mini" aria-hidden="true">
                  <AppScreen name={tile.screen} sizes="250px" />
                </div>
                <span className="glare" aria-hidden="true" />
              </article>
            ))}
          </div>
        </div>
      </section>

      <section className="section soft" aria-labelledby="sport-title">
        <div className="wrap grid g2" style={{ alignItems: "center", gap: "var(--space-16)" }}>
          <div>
            <p className="eyebrow">{t("home.sport_eyebrow")}</p>
            <h2 id="sport-title" className="h2 mt16 reveal">
              {t.rich("home.sport_title", rich)}
            </h2>
            <p className="lead mt24">{t("home.sport_lead")}</p>
            <ul className="stack mt32" style={{ listStyle: "none", padding: 0 }}>
              {sportItems.map(([icon, label]) => (
                <li key={icon} className="row">
                  <span className="ib">
                    <Icon name={icon} />
                  </span>
                  <b>{label}</b>
                </li>
              ))}
            </ul>
          </div>
          <div className="duo reveal" role="img" aria-label={t("home.balance_chart")}>
            <AppScreen name="sport" className="tilt back" sizes="280px" />
            <AppScreen name="balance" className="tilt front" sizes="280px" />
          </div>
        </div>
      </section>

      <section className="section" aria-labelledby="content-title">
        <div className="wrap">
          <div className="row wrapf" style={{ alignItems: "flex-end" }}>
            <div className="grow">
              <p className="eyebrow">{t("home.content_eyebrow")}</p>
              <h2 id="content-title" className="h2 mt16 reveal">
                {t.rich("home.content_title", rich)}
              </h2>
            </div>
            <p className="muted" style={{ maxInlineSize: 400 }}>
              {t("home.content_lead")}
            </p>
          </div>
          <ul className="grid g4 mt48" style={{ listStyle: "none", padding: 0 }}>
            {(["ndole", "yassa", "baobab", "moringa"] as const).map((name) => (
              <li key={name} className="card flush">
                <Photo name={name} alt="" height={200} sizes="(max-width: 900px) 100vw, 280px" radius="0" />
                <div style={{ padding: "var(--space-4)" }}>
                  <h3 style={{ fontSize: "var(--text-lg)" }}>{t(`home.content_${name}`)}</h3>
                  <p className="small muted">{t(`home.content_${name}_meta`)}</p>
                </div>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className="section brand" aria-labelledby="pricing-title">
        <div className="wrap center">
          <p className="eyebrow">{t("home.pricing_eyebrow")}</p>
          <h2 id="pricing-title" className="h2 mt16 reveal">
            {t.rich("home.pricing_title", richOnBrand)}
          </h2>
          <div className="mt48" style={{ textAlign: "start", color: "var(--text)" }}>
            {plans.ok ? <PlanCards plans={plans.data.plans} comparison={plans.data.comparison} /> : <p className="note warn">{t("pricing.unavailable")}</p>}
          </div>
          <Link className="btn light mt48" href="/pricing">
            {t("home.pricing_cta")}
          </Link>
        </div>
      </section>

      <section className="section" aria-labelledby="quotes-title">
        <div className="wrap">
          <p className="eyebrow">{t("home.quotes_eyebrow")}</p>
          <h2 id="quotes-title" className="h2 mt16 reveal">
            {t.rich("home.quotes_title", rich)}
          </h2>
          <ul className="grid g3 mt48" style={{ listStyle: "none", padding: 0 }}>
            {([1, 2, 3] as const).map((n) => (
              <li key={n} className="card">
                <figure style={{ margin: 0 }}>
                  <p className="stars" role="img" aria-label={t("a11y.rating", { stars: 5 })}>
                    {Array.from({ length: 5 }, (_, i) => (
                      <Icon key={i} name="star" />
                    ))}
                  </p>
                  <blockquote className="mt16" style={{ margin: 0, fontSize: "var(--text-lg)" }}>
                    {t(`home.quote${n}`)}
                  </blockquote>
                  <figcaption className="mt24 small">
                    <b>{t(`home.quote${n}_name`)}</b> · <span className="muted">{t(`home.quote${n}_city`)}</span>
                  </figcaption>
                </figure>
              </li>
            ))}
          </ul>
        </div>
      </section>

      {faqItems.length > 0 ? (
        <section className="section" style={{ paddingBlockStart: 0 }} aria-labelledby="faq-title">
          <div className="narrow">
            <h2 id="faq-title" className="h2 center">
              {t("home.faq_title")}
            </h2>
            <div className="mt32">
              <FaqItems items={faqItems} locale={locale} />
            </div>
            <p className="center mt32">
              <Link className="btn ghost" href="/faq">
                {t("home.faq_cta")}
              </Link>
            </p>
          </div>
        </section>
      ) : null}

      <section className="section tight" aria-labelledby="final-title">
        <div className="wrap">
          <div className="card ink row wrapf" style={{ padding: "clamp(var(--space-8), 6vw, var(--space-16))", justifyContent: "space-between", gap: "var(--space-10)", borderRadius: "calc(var(--r-xl) * 1.25)" }}>
            <div>
              <h2 id="final-title" className="h2">
                {t.rich("home.final_title", richOnBrand)}
              </h2>
              <div className="mt32">
                <StoreButtons raised />
              </div>
            </div>
            <div className="hide-m">
              <QrCode />
            </div>
          </div>
        </div>
      </section>

      <HomeMotion />

      <JsonLd
        data={{
          "@context": "https://schema.org",
          "@type": "MobileApplication",
          name: "Omeo",
          url: siteOrigin,
          image: `${siteOrigin}/icon.svg`,
          inLanguage: LOCALES,
          screenshot: ["home", "photo", "balance", "journal"].map((name) => `${siteOrigin}/screens/${name}.webp`),
          publisher: { "@id": `${siteOrigin}/#organization` },
          applicationCategory: "HealthApplication",
          applicationSubCategory: "Nutrition",
          operatingSystem: "Android, iOS",
          description: t("meta.app_description"),
          ...(downloadUrls.length ? { downloadUrl: downloadUrls } : {}),
          offers: { "@type": "Offer", price: "0", priceCurrency: "USD" },
        }}
      />
    </>
  );
}

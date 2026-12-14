import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { Icon } from "@/components/icons/Icon";
import { metadataLocale, pageLocale } from "@/i18n/page";
import { pageMetadata } from "@/lib/seo";
import source from "@/server/data/source";
import { env, siteOrigin } from "@/server/env";

import { BetaSignupForm } from "./BetaForms";

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/beta">): Promise<Metadata> {
  const locale = await metadataLocale(params);
  if (!locale) return {};
  const t = await getTranslations({ locale, namespace: "web.beta" });
  return pageMetadata({
    origin: siteOrigin,
    locale,
    path: "/beta",
    title: t("meta_title"),
    description: t("meta_description"),
  });
}

/** Programme bêta : inscription, confirmation par email, validation par l'équipe, puis lien de la dernière version. */
export default async function BetaPage({
  params,
}: PageProps<"/[locale]/beta">) {
  const locale = await pageLocale(params);
  const [t, config] = await Promise.all([
    getTranslations("web.beta"),
    source.content.config(locale),
  ]);
  const open = config.ok && config.data.beta_signup_open === true;
  const captcha =
    source.captchaRequired && env.TURNSTILE_SITE_KEY
      ? { siteKey: env.TURNSTILE_SITE_KEY, locale }
      : undefined;

  return (
    <div
      className="narrow"
      style={{ paddingBlock: "var(--space-16) var(--section)" }}
    >
      <p className="eyebrow">{t("eyebrow")}</p>
      <h1 className="h2 mt16">{t("title")}</h1>
      <p className="lead mt16">{t("lead")}</p>
      <ol className="stack mt24" style={{ gap: "var(--space-2)" }}>
        {([1, 2, 3] as const).map((n) => (
          <li key={n}>{t(`step${n}`)}</li>
        ))}
      </ol>
      <div className="mt32">
        {open ? (
          <BetaSignupForm
            captcha={captcha}
            labels={{
              title: t("form_title"),
              email: t("email"),
              name: t("name"),
              platform: t("platform"),
              android: t("android"),
              ios: t("ios"),
              consent: t("consent"),
              submit: t("submit"),
              sending: t("sending"),
              sentTitle: t("sent_title"),
              sentBody: t.raw("sent_body") as string,
            }}
          />
        ) : (
          <p className="note info" role="status">
            <Icon name="info" />
            <span>{t("closed")}</span>
          </p>
        )}
      </div>
    </div>
  );
}

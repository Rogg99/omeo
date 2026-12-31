import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { Icon } from "@/components/icons/Icon";
import { pageLocale } from "@/i18n/page";

import { VerifyEmailForm } from "./VerifyEmailForm";

export const metadata: Metadata = { robots: { index: false, follow: false }, referrer: "no-referrer" };

/** Lien reçu par email (vérification, ou changement d'adresse). */
export default async function VerifyEmailPage({ params, searchParams }: PageProps<"/[locale]/verify-email">) {
  await pageLocale(params);
  const [t, query] = await Promise.all([getTranslations("web.verify_email"), searchParams]);
  const token = typeof query.token === "string" ? query.token : undefined;

  return (
    <div className="narrow" style={{ paddingBlock: "var(--space-16) var(--section)" }}>
      <h1 className="h2">{t("title")}</h1>
      {token ? (
        <>
          <p className="lead mt16">{t("body")}</p>
          <div className="mt24">
            <VerifyEmailForm
              token={token}
              labels={{
                submit: t("submit"),
                sending: t("sending"),
                invalid: t("invalid"),
                doneTitle: t("done_title"),
                doneBody: t("done_body"),
              }}
            />
          </div>
        </>
      ) : (
        <p className="note danger mt24" role="alert">
          <Icon name="alert" />
          <span>{t("missing")}</span>
        </p>
      )}
    </div>
  );
}

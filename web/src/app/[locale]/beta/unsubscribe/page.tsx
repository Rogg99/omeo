import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { Icon } from "@/components/icons/Icon";
import { pageLocale } from "@/i18n/page";

import { BetaTokenForm } from "../BetaForms";

export const metadata: Metadata = {
  robots: { index: false, follow: false },
  referrer: "no-referrer",
};

/** Lien reçu par email : l'action ne part qu'après un clic explicite. */
export default async function BetaTokenPage({
  params,
  searchParams,
}: PageProps<"/[locale]/beta/unsubscribe">) {
  await pageLocale(params);
  const [t, query] = await Promise.all([
    getTranslations("web.beta"),
    searchParams,
  ]);
  const token = typeof query.token === "string" ? query.token : undefined;
  return (
    <div
      className="narrow"
      style={{ paddingBlock: "var(--space-16) var(--section)" }}
    >
      <h1 className="h2">{t("unsubscribe_title")}</h1>
      <div className="mt24">
        {token ? (
          <BetaTokenForm
            kind="unsubscribe"
            token={token}
            labels={{
              submit: t("unsubscribe_submit"),
              sending: t("sending"),
              invalid: t("token_invalid"),
              doneTitle: t("unsubscribe_done_title"),
              doneBody: t("unsubscribe_done_body"),
            }}
          />
        ) : (
          <p className="note danger" role="alert">
            <Icon name="alert" />
            <span>{t("token_invalid")}</span>
          </p>
        )}
      </div>
    </div>
  );
}

import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { Icon } from "@/components/icons/Icon";
import { pageLocale } from "@/i18n/page";

import { ResetPasswordForm } from "./ResetPasswordForm";

export const metadata: Metadata = { robots: { index: false, follow: false }, referrer: "no-referrer" };

/** Lien « mot de passe oublié » reçu par email. */
export default async function ResetPasswordPage({ params, searchParams }: PageProps<"/[locale]/reset-password">) {
  await pageLocale(params);
  const [t, query] = await Promise.all([getTranslations("web.reset_password"), searchParams]);
  const token = typeof query.token === "string" ? query.token : undefined;

  return (
    <div className="narrow" style={{ paddingBlock: "var(--space-16) var(--section)" }}>
      <h1 className="h2">{t("title")}</h1>
      {token ? (
        <div className="mt24">
          <ResetPasswordForm
            token={token}
            labels={{
              password: t("password"),
              confirm: t("confirm"),
              rules: t("rules"),
              submit: t("submit"),
              sending: t("sending"),
              invalid: t("invalid"),
              doneTitle: t("done_title"),
              doneBody: t("done_body"),
            }}
          />
        </div>
      ) : (
        <p className="note danger mt24" role="alert">
          <Icon name="alert" />
          <span>{t("missing")}</span>
        </p>
      )}
    </div>
  );
}

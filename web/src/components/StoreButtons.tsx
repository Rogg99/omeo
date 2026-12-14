import { getLocale, getTranslations } from "next-intl/server";

import type { Locale } from "@/i18n/routing";
import source from "@/server/data/source";
import { appStoreUrl, playStoreUrl, type StoreUrls } from "@/server/stores";

import { AppleIcon, PlayIcon } from "./icons/Icon";

type StoreButtonsProps = { raised?: boolean; inviteCode?: string; id?: string };

/** Liens publiés des stores (admin > réglages > app.store_urls). Erreur de l'API = aucun lien. */
export async function storeUrls(locale: Locale): Promise<StoreUrls> {
  const config = await source.content.config(locale);
  return config.ok ? (config.data.store_urls ?? {}) : {};
}

/**
 * Boutons Google Play et App Store (liens directs, aucun script). Un store sans lien publié n'a pas de
 * bouton ; sans aucun lien, le site affiche seulement « Bientôt disponible ».
 */
export async function StoreButtons({ raised = false, inviteCode, id }: StoreButtonsProps) {
  const locale = (await getLocale()) as Locale;
  const [t, urls] = await Promise.all([getTranslations("web.store"), storeUrls(locale)]);
  const play = playStoreUrl(urls, inviteCode);
  const apple = appStoreUrl(urls);
  if (!play && !apple) {
    return (
      <div className="row wrapf" id={id}>
        <p className={`store${raised ? " raised" : ""}`} role="status">
          <span>
            <b>{t("coming_soon")}</b>
          </span>
        </p>
      </div>
    );
  }
  const className = `store${raised ? " raised" : ""}`;
  return (
    <div className="row wrapf" id={id}>
      {play ? (
        <a className={className} href={play} data-store="android">
          <PlayIcon />
          <span>
            <small>{t("play_small")}</small>
            <b>{t("play_name")}</b>
          </span>
        </a>
      ) : null}
      {apple ? (
        <a className={className} href={apple} data-store="ios">
          <AppleIcon />
          <span>
            <small>{t("apple_small")}</small>
            <b>{t("apple_name")}</b>
          </span>
        </a>
      ) : null}
    </div>
  );
}

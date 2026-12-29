import { getTranslations } from "next-intl/server";

import { storeLinks } from "@/server/stores";

import { AppleIcon, PlayIcon } from "./icons/Icon";

type StoreButtonsProps = { raised?: boolean; inviteCode?: string; id?: string };

/**
 * Boutons Google Play et App Store (liens directs, aucun script), selon les réglages de l'admin :
 * masqué, « Bientôt disponible » sans lien, ou lien vers le store.
 */
export async function StoreButtons({
  raised = false,
  inviteCode,
  id,
}: StoreButtonsProps) {
  const [t, links] = await Promise.all([
    getTranslations("web.store"),
    storeLinks(inviteCode),
  ]);
  if (!links.length) return null;
  const className = `store${raised ? " raised" : ""}`;
  return (
    <div className="row wrapf" id={id}>
      {links.map(({ platform, url }) => {
        const android = platform === "android";
        const content = (
          <>
            {android ? <PlayIcon /> : <AppleIcon />}
            <span>
              <small>
                {url ? t(android ? "play_small" : "apple_small") : t("soon")}
              </small>
              <b>{t(android ? "play_name" : "apple_name")}</b>
            </span>
          </>
        );
        return url ? (
          <a
            key={platform}
            className={className}
            href={url}
            data-store={platform}
          >
            {content}
          </a>
        ) : (
          <span
            key={platform}
            className={`${className} soon`}
            data-store={platform}
          >
            {content}
          </span>
        );
      })}
    </div>
  );
}

import { cacheLife } from "next/cache";
import { getTranslations } from "next-intl/server";
import QRCode from "qrcode";

import { siteOrigin } from "@/server/env";
import { anyAvailable, storeLinks } from "@/server/stores";

/** SVG du QR code, calculé une fois puis mis en cache (aucun calcul côté navigateur). */
async function qrSvg(target: string): Promise<string> {
  "use cache";
  cacheLife("max");
  const svg = await QRCode.toString(target, { type: "svg", margin: 0, errorCorrectionLevel: "M", color: { dark: "#000000ff", light: "#ffffff00" } });
  // Couleur héritée du CSS (token --ink-950 sur .qr) plutôt qu'une valeur en dur.
  return svg.replace(/#000000(ff)?(?![0-9a-f])/gi, "currentColor");
}

/** QR code vers /download, qui renvoie vers le bon store selon le téléphone ; absent si aucun store n'est encore disponible. */
export async function QrCode({ hint }: { hint?: string } = {}) {
  const links = await storeLinks();
  if (!anyAvailable(links)) return null;
  const [t, svg] = await Promise.all([getTranslations("web.store"), qrSvg(`${siteOrigin}/download`)]);
  const qr = (
    // SVG produit par la bibliothèque qrcode à partir d'une URL du site : aucune donnée externe.
    <div className="qr" role="img" aria-label={t("qr_label")} dangerouslySetInnerHTML={{ __html: svg }} />
  );
  if (!hint) return qr;
  return (
    <div className="row hide-m" style={{ marginInlineStart: "var(--space-3)" }}>
      {qr}
      <span className="small hero-note" style={{ maxInlineSize: 110 }}>
        {hint}
      </span>
    </div>
  );
}

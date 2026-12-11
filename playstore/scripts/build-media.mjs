// Génère les visuels de la fiche Google Play à partir des captures de l'app
// (playstore/raw/<langue>/*.png, produites par le test Flutter
// mobile/test/store/play_screenshots_test.dart) et des textes de
// playstore/listings/<langue>/screenshots.json.
//
//   cd mobile && PLAY_SCREENSHOTS=1 fvm flutter test test/store --tags screenshots
//   node playstore/scripts/build-media.mjs
//
// Dépendances empruntées aux projets voisins (aucune installation) :
// @playwright/test (admin) et sharp (web, via next). CHROME_PATH : un Chromium
// déjà installé, si celui attendu par Playwright manque.
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync } from "node:fs";
import { createRequire } from "node:module";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const repo = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const { chromium } = createRequire(join(repo, "admin", "package.json"))("@playwright/test");
const nextRequire = createRequire(createRequire(join(repo, "web", "package.json")).resolve("next"));
const sharp = nextRequire("sharp");

const root = join(repo, "playstore");
// Polices en data URL : une page about:blank ne peut pas charger de fichiers locaux.
const font = (f) => `data:font/ttf;base64,${readFileSync(join(repo, "mobile", "assets", "fonts", f)).toString("base64")}`;
const C = { cream2: "#f6f1e7", ink: "#151411", brown: "#5b3f2c", sage100: "#e2e8da" };
const GLYPH = "M55.98 32.98A24 24 0 1 1 41.12 9.8A8.5 8.5 0 0 0 50.21 21.41A7 7 0 0 0 55.98 32.98Z";
const FONTS = `
@font-face{font-family:SG;src:url(${font("SpaceGrotesk.ttf")})}
@font-face{font-family:DM;src:url(${font("DMSans.ttf")})}
*{margin:0;box-sizing:border-box}`;
const glyph = (size, fill) => `<svg width="${size}" height="${size}" viewBox="0 0 64 64"><path fill="${fill}" d="${GLYPH}"/></svg>`;

const browser = await chromium.launch({ executablePath: process.env.CHROME_PATH || undefined });

/** Rend un fragment HTML à la taille exacte demandée, sans transparence. */
async function render(html, width, height, file) {
  const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 });
  await page.setContent(`<!doctype html><meta charset=utf-8><style>${FONTS}</style>${html}`, { waitUntil: "load" });
  await page.evaluate(() => document.fonts.ready);
  const png = await page.screenshot({ type: "png" });
  await page.close();
  await sharp(png).flatten({ background: C.cream2 }).removeAlpha().png().toFile(file);
  console.log("→", file.slice(repo.length + 1));
}

const capture = (lang, name) =>
  `data:image/png;base64,${readFileSync(join(root, "raw", lang, `${name}.png`)).toString("base64")}`;

/**
 * Téléphone Android : la capture (1080 × 1920) sous une barre d'état Android
 * et une caméra en poinçon, dans un cadre aux bords fins. [w] : largeur.
 */
function phone(src, w) {
  const s = w / 1080; // échelle des pixels de la capture
  const bar = 63 * s; // barre d'état : 24 dp à 2,625
  const icon = 26 * s;
  return `<div style="width:${w}px;padding:${14 * s}px;border-radius:${110 * s}px;background:${C.ink};box-shadow:0 40px 80px rgba(43,31,23,.28)">
    <div style="position:relative;border-radius:${96 * s}px;overflow:hidden">
      <img src="${src}" style="display:block;width:100%">
      <div style="position:absolute;inset:0 0 auto 0;height:${bar}px;display:flex;align-items:center;justify-content:space-between;padding:0 ${60 * s}px;font:600 ${30 * s}px DM;color:${C.ink}">
        <span>12:30</span>
        <span style="display:flex;gap:${10 * s}px;align-items:center">
          <svg width="${icon}" height="${icon}" viewBox="0 0 24 24"><path fill="${C.ink}" d="M12 21 0 7a17 17 0 0 1 24 0z"/></svg>
          <svg width="${icon}" height="${icon}" viewBox="0 0 24 24"><path fill="${C.ink}" d="M2 22 22 2v20z"/></svg>
          <svg width="${icon * 0.6}" height="${icon}" viewBox="0 0 14 24"><path fill="${C.ink}" d="M4 2h6v2h3v20H1V4h3z"/></svg>
        </span>
      </div>
      <div style="position:absolute;top:${(bar - 30 * s) / 2}px;left:50%;width:${30 * s}px;height:${30 * s}px;margin-left:${-15 * s}px;border-radius:50%;background:${C.ink}"></div>
    </div>
  </div>`;
}

// Icône : 512 × 512.
mkdirSync(join(root, "graphics"), { recursive: true });
await render(
  `<div style="width:512px;height:512px;background:${C.ink};display:grid;place-items:center">${glyph(300, "#fff")}</div>`,
  512, 512, join(root, "graphics", "icon-512.png"),
);

for (const lang of readdirSync(join(root, "listings"))) {
  if (!existsSync(join(root, "raw", lang))) throw new Error(`Captures manquantes : playstore/raw/${lang}`);
  const spec = JSON.parse(readFileSync(join(root, "listings", lang, "screenshots.json"), "utf8"));
  const dir = join(root, "graphics", lang);
  rmSync(dir, { recursive: true, force: true });
  mkdirSync(join(dir, "phone"), { recursive: true });

  // Bannière : 1024 × 500.
  const [a, b] = spec.feature.screens.map((n) => capture(lang, n));
  await render(
    `<div style="width:1024px;height:500px;background:${C.cream2};position:relative;overflow:hidden;font-family:SG">
       <div style="position:absolute;left:64px;top:0;bottom:0;width:470px;display:flex;flex-direction:column;justify-content:center;gap:22px">
         <div style="display:flex;align-items:center;gap:14px;color:${C.ink};font:700 44px SG">${glyph(52, C.ink)}Omeo</div>
         <div style="font:700 46px/1.08 SG;color:${C.ink};white-space:pre-line">${spec.feature.title}</div>
         <div style="font:400 22px/1.35 DM;color:${C.brown}">${spec.feature.subtitle}</div>
       </div>
       <div style="position:absolute;right:210px;top:70px;transform:rotate(-6deg)">${phone(a, 230)}</div>
       <div style="position:absolute;right:30px;top:40px;transform:rotate(4deg)">${phone(b, 230)}</div>
     </div>`,
    1024, 500, join(dir, "feature-graphic.png"),
  );

  // Captures téléphone : 1080 × 1920 (9:16).
  for (const [i, s] of spec.screens.entries()) {
    const bg = i % 2 ? C.sage100 : C.cream2;
    await render(
      `<div style="width:1080px;height:1920px;background:${bg};display:flex;flex-direction:column;align-items:center;overflow:hidden">
         <div style="padding:120px 90px 0;text-align:center">
           <div style="font:700 78px/1.08 SG;color:${C.ink}">${s.title}</div>
           <div style="margin-top:28px;font:400 40px/1.35 DM;color:${C.brown}">${s.subtitle}</div>
         </div>
         <div style="margin-top:80px">${phone(capture(lang, s.screen), 760)}</div>
       </div>`,
      1080, 1920, join(dir, "phone", `${String(i + 1).padStart(2, "0")}-${s.screen}.png`),
    );
  }
}
await browser.close();

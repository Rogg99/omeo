// Génère les visuels de la fiche Google Play à partir des maquettes (previews/mobile)
// et des textes de playstore/listings/<langue>/screenshots.json.
//
//   node playstore/scripts/build-media.mjs
//
// Dépendances empruntées aux projets voisins (aucune installation) :
// @playwright/test (admin) et sharp (web, via next). CHROME_PATH : un Chromium
// déjà installé, si celui attendu par Playwright manque.
import { mkdirSync, readdirSync, readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const repo = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const { chromium } = createRequire(join(repo, "admin", "package.json"))("@playwright/test");
const nextRequire = createRequire(createRequire(join(repo, "web", "package.json")).resolve("next"));
const sharp = nextRequire("sharp");

const root = join(repo, "playstore");
// Polices en data URL : une page about:blank ne peut pas charger de fichiers locaux.
const font = (f) => `data:font/ttf;base64,${readFileSync(join(repo, "mobile", "assets", "fonts", f)).toString("base64")}`;
const C = { cream: "#fbf8f2", cream2: "#f6f1e7", ink: "#151411", brown: "#5b3f2c", orange: "#e2742b", sage: "#43553c", sage100: "#e2e8da" };
const GLYPH = "M55.98 32.98A24 24 0 1 1 41.12 9.8A8.5 8.5 0 0 0 50.21 21.41A7 7 0 0 0 55.98 32.98Z";
const FONTS = `
@font-face{font-family:SG;src:url(${font("SpaceGrotesk.ttf")})}
@font-face{font-family:DM;src:url(${font("DMSans.ttf")})}
@font-face{font-family:AR;src:url(${font("IBMPlexSansArabic-SemiBold.ttf")})}
*{margin:0;box-sizing:border-box}`;
const glyph = (size, fill) => `<svg width="${size}" height="${size}" viewBox="0 0 64 64"><path fill="${fill}" d="${GLYPH}"/></svg>`;

const browser = await chromium.launch({ executablePath: process.env.CHROME_PATH || undefined });

/** Rend un fragment HTML à la taille exacte demandée. */
async function render(html, width, height, file, { jpeg = false } = {}) {
  const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 });
  await page.setContent(`<!doctype html><meta charset=utf-8><style>${FONTS}</style>${html}`, { waitUntil: "load" });
  await page.evaluate(() => document.fonts.ready);
  const png = await page.screenshot({ type: "png" });
  await page.close();
  const img = sharp(png).flatten({ background: C.cream }).removeAlpha();
  await (jpeg ? img.jpeg({ quality: 92 }) : img.png()).toFile(file);
  console.log("→", file.slice(repo.length + 1));
}

/** Page des maquettes, ouverte une seule fois. */
let previewPage;
async function previews() {
  if (!previewPage) {
    previewPage = await browser.newPage({ viewport: { width: 600, height: 1000 }, deviceScaleFactor: 3 });
    await previewPage.goto(pathToFileURL(join(repo, "previews", "mobile", "index.html")).href, { waitUntil: "domcontentloaded" });
    await previewPage.waitForFunction(() => window.M && window.M.screens.length > 0);
  }
  return previewPage;
}

/** Capture d'un écran de maquette (PNG en data URL). */
const screens = new Map();
async function screen(id) {
  if (screens.has(id)) return screens.get(id);
  const page = await previews();
  const ok = await page.evaluate((id) => {
    const s = window.M.screens.find((x) => x.id === id);
    if (!s) return false;
    document.body.innerHTML = '<div id="cap" style="padding:20px;--z:1">' + window.M.frame(s) + "</div>";
    document.body.style.background = "transparent";
    return true;
  }, id);
  if (!ok) throw new Error(`Écran introuvable : ${id}`);
  // Prénom affiché sur les captures de la fiche.
  await page.evaluate(() => {
    const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
    while (walker.nextNode()) walker.currentNode.nodeValue = walker.currentNode.nodeValue.replaceAll("Franck", "Oumar");
  });
  await page.evaluate(() => Promise.all([...document.images].map((i) => i.decode().catch(() => {}))));
  await page.waitForTimeout(300);
  const png = await page.locator("#cap .screen").screenshot({ omitBackground: true });
  const url = `data:image/png;base64,${png.toString("base64")}`;
  screens.set(id, url);
  return url;
}

const phone = (src, w) =>
  `<div style="width:${w}px;border-radius:${w * 0.12}px;padding:${w * 0.03}px;background:${C.ink};box-shadow:0 40px 80px rgba(43,31,23,.28)">
     <img src="${src}" style="display:block;width:100%;border-radius:${w * 0.095}px"></div>`;

// Icône : 512 × 512, PNG.
mkdirSync(join(root, "graphics"), { recursive: true });
await render(
  `<div style="width:512px;height:512px;background:${C.ink};display:grid;place-items:center">${glyph(300, "#fff")}</div>`,
  512, 512, join(root, "graphics", "icon-512.png"),
);

for (const lang of readdirSync(join(root, "listings"))) {
  const spec = JSON.parse(readFileSync(join(root, "listings", lang, "screenshots.json"), "utf8"));
  const dir = join(root, "graphics", lang);
  mkdirSync(join(dir, "phone"), { recursive: true });
  const rtl = lang.startsWith("ar");
  const family = rtl ? "AR,DM" : "SG,DM";

  // Bannière : 1024 × 500, sans transparence.
  const a = await screen("HOM-01");
  const b = await screen("MEA-04");
  await render(
    `<div dir="${rtl ? "rtl" : "ltr"}" style="width:1024px;height:500px;background:${C.cream2};position:relative;overflow:hidden;font-family:${family}">
       <div style="position:absolute;inset-inline-start:64px;top:0;bottom:0;width:470px;display:flex;flex-direction:column;justify-content:center;gap:22px">
         <div style="display:flex;align-items:center;gap:14px;color:${C.ink};font:700 44px ${family}">${glyph(52, C.ink)}Omeo</div>
         <div style="font:700 46px/1.08 ${family};color:${C.ink};white-space:pre-line">${spec.feature.title}</div>
         <div style="font:400 22px/1.35 DM;color:${C.brown}">${spec.feature.subtitle}</div>
       </div>
       <div style="position:absolute;inset-inline-end:210px;top:70px;transform:rotate(${rtl ? 6 : -6}deg)">${phone(a, 230)}</div>
       <div style="position:absolute;inset-inline-end:30px;top:40px;transform:rotate(${rtl ? -4 : 4}deg)">${phone(b, 230)}</div>
     </div>`,
    1024, 500, join(dir, "feature-graphic.png"),
  );

  // Captures téléphone : 1080 × 1920 (9:16).
  for (const [i, s] of spec.screens.entries()) {
    const src = await screen(s.id);
    const bg = i % 2 ? C.sage100 : C.cream2;
    await render(
      `<div dir="${rtl ? "rtl" : "ltr"}" style="width:1080px;height:1920px;background:${bg};display:flex;flex-direction:column;align-items:center;font-family:${family};overflow:hidden">
         <div style="padding:120px 90px 0;text-align:center">
           <div style="font:700 78px/1.08 ${family};color:${C.ink}">${s.title}</div>
           <div style="margin-top:28px;font:400 40px/1.35 DM;color:${C.brown}">${s.subtitle}</div>
         </div>
         <div style="margin-top:80px">${phone(src, 720)}</div>
       </div>`,
      1080, 1920, join(dir, "phone", `${String(i + 1).padStart(2, "0")}-${s.id.toLowerCase()}.png`),
    );
  }
}
await browser.close();

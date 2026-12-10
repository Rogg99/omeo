// Photographie des écrans de previews/mobile pour le site vitrine (web/public/screens/*.webp).
// Les écrans viennent des maquettes : rien n'est redessiné à la main côté site.
//
// Usage, depuis un dossier où playwright-core et sharp sont installés :
//   node <repo>/scripts/capture-app-screens.mjs
import { mkdirSync } from "node:fs";
import { createRequire } from "node:module";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const require = createRequire(join(process.cwd(), "noop.js"));
const { chromium } = require("playwright-core");
const sharp = require("sharp");

const repo = join(dirname(fileURLToPath(import.meta.url)), "..");
const out = join(repo, "web", "public", "screens");
mkdirSync(out, { recursive: true });

/** Écran de maquette → nom du fichier publié. */
const SCREENS = {
  "HOM-01": "home",
  "MEA-02": "photo",
  "MEA-04": "portions",
  "HIS-01": "journal",
  "PRO-01": "progress",
  "SPO-01": "sport",
  "SPO-04": "balance",
  "CHA-02": "challenge",
};

// CHROME_PATH : un Chromium déjà installé, si la version attendue par playwright-core manque.
const browser = await chromium.launch({ executablePath: process.env.CHROME_PATH || undefined });
const page = await browser.newPage({ viewport: { width: 600, height: 1000 }, deviceScaleFactor: 2 });
await page.goto(pathToFileURL(join(repo, "previews", "mobile", "index.html")).href);
await page.waitForFunction(() => window.M && window.M.screens.length > 0);

for (const [id, name] of Object.entries(SCREENS)) {
  const found = await page.evaluate((id) => {
    const s = window.M.screens.find((x) => x.id === id);
    if (!s) return false;
    document.body.innerHTML = '<div id="cap" style="padding:20px;--z:1">' + window.M.frame(s) + "</div>";
    document.body.style.background = "#fff";
    return true;
  }, id);
  if (!found) throw new Error(`Écran introuvable : ${id}`);
  await page.evaluate(() => Promise.all([...document.images].map((i) => i.decode().catch(() => {}))));
  await page.waitForTimeout(300);
  const png = await page.locator("#cap .screen").screenshot();
  await sharp(png).resize({ width: 600 }).webp({ quality: 82 }).toFile(join(out, `${name}.webp`));
  console.log(`${id} → screens/${name}.webp`);
}
await browser.close();

import { expect, test } from "@playwright/test";

import { ACCOUNTS, confirmStepUp, expectAccessible, login } from "./support";

/** Chaque module s'ouvre, sans erreur et sans violation d'accessibilité sérieuse. */
const PAGES = [
  { path: "/billing", heading: "Abonnements et paiements" },
  { path: "/billing?tab=payments", heading: "Abonnements et paiements" },
  { path: "/billing/plans", heading: "Offres et quotas" },
  { path: "/billing/promo", heading: "Codes promo" },
  { path: "/support", heading: "Support" },
  { path: "/feedback", heading: "Avis sur les analyses" },
  { path: "/campaigns", heading: "Campagnes" },
  { path: "/campaigns/new", heading: "Nouvelle campagne" },
  { path: "/team", heading: "Équipe" },
  { path: "/settings", heading: "Réglages" },
  { path: "/translations", heading: "Traductions" },
] as const;

test.describe("Modules", () => {
  test("toutes les pages s'ouvrent (super-admin)", async ({ page }) => {
    await login(page, ACCOUNTS.superadmin);
    for (const { path, heading } of PAGES) {
      await page.goto(path);
      await expect(page.getByRole("heading", { level: 1, name: heading }), path).toBeVisible();
      await expectAccessible(page);
    }
  });

  test("support : ouvrir une demande et y ajouter une note interne", async ({ page }) => {
    await login(page, ACCOUNTS.support, "/support");
    await page.locator("table a.row-link").first().click();
    await expect(page.getByRole("heading", { name: "Suivi" })).toBeVisible();
    await expectAccessible(page);
    await page.getByRole("tab", { name: "Note interne" }).click();
    await page.locator("#reply-body").fill("Note du test de bout en bout");
    await page.getByRole("button", { name: "Ajouter la note" }).click();
    await expect(page.getByText("Note du test de bout en bout")).toBeVisible();
  });

  test("avis : ouvrir un avis et le marquer traité", async ({ page }) => {
    await login(page, ACCOUNTS.moderation, "/feedback");
    await page.locator("table a.row-link").first().click();
    await expect(page.getByRole("heading", { name: "Suites à donner" })).toBeVisible();
    await expectAccessible(page);
    await page.getByRole("button", { name: "Marquer traité" }).click();
    await expect(page.getByText("Avis traité", { exact: true })).toBeVisible();
  });

  test("codes promo : création", async ({ page }) => {
    await login(page, ACCOUNTS.finance, "/billing/promo");
    const code = `E2E${Date.now().toString().slice(-6)}`;
    await page.getByRole("button", { name: "Nouveau code" }).click();
    const dialog = page.getByRole("dialog", { name: "Nouveau code" });
    await dialog.getByLabel("Code").fill(code);
    await dialog.getByRole("button", { name: "Créer le code" }).click();
    await expect(page.getByRole("cell", { name: code })).toBeVisible();
  });

  test("campagne : création d'un brouillon puis test", async ({ page }) => {
    await login(page, ACCOUNTS.superadmin, "/campaigns/new");
    await page.getByLabel("Titre FR").fill("Campagne de test");
    await page.getByLabel("Texte FR").fill("Bonjour !");
    await expect(page.getByText(/destinataires/)).toBeVisible();
    await page.getByRole("button", { name: "Créer le brouillon" }).click();
    await expect(page.getByRole("heading", { level: 1, name: "Campagne de test" })).toBeVisible();
    await page.getByRole("button", { name: "M'envoyer un test" }).click();
    await expect(page.getByText("Test envoyé sur ton appareil", { exact: true })).toBeVisible();
  });

  test("équipe : réservée à team.manage", async ({ page }) => {
    await login(page, ACCOUNTS.support, "/team");
    await expect(page.getByRole("heading", { level: 1, name: "Équipe" })).toHaveCount(0);
  });

  test("réglages : modification avec motif et step-up", async ({ page }) => {
    await login(page, ACCOUNTS.superadmin, "/settings");
    const field = page.getByLabel("Essai standard (jours)");
    const value = Number(await field.inputValue());
    await field.fill(String(value === 3 ? 4 : 3));
    await page.getByRole("button", { name: "Enregistrer les réglages" }).click();
    const dialog = page.getByRole("dialog", { name: "Enregistrer les réglages" });
    await dialog.getByLabel("Motif").fill("Test de bout en bout");
    await dialog.getByRole("button", { name: "Enregistrer les réglages" }).click();
    if (await page.getByRole("dialog", { name: "Confirme ton identité" }).isVisible()) await confirmStepUp(page);
    await expect(page.getByText("Réglages enregistrés", { exact: true })).toBeVisible();
  });
});

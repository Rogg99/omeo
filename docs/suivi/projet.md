# Suivi du projet Omeo (tous les pans)

> Mis à jour le 11 décembre 2026. Le détail écran par écran du mobile est dans [mobile.md](mobile.md).
> **Mise à jour :** chaque session modifie ce fichier dans le commit qui termine un module, avec le statut et la date de la ligne concernée.

## Légende

| Statut | Signification |
|---|---|
| ✅ Fait | Terminé et fusionné dans `main` |
| 🔀 À fusionner | Terminé sur une branche, pas encore dans `main` |
| 🚧 En cours | Commencé |
| ⏳ À faire | Pas commencé |
| ⛔ Bloqué | Attend une décision ou un élément externe (voir [Blocages](#blocages)) |

## Vue d'ensemble

| Pan | Dossier | Spécification | État | Avancement |
|---|---|---|---|---|
| Contrat OpenAPI | `contracts/` | [CHANGES.md](../../contracts/CHANGES.md) | ✅ version 1.2.0, lint Redocly propre | 100 % (1 correctif de génération Dart ouvert) |
| API (Django) | `api/` | [prompts/api.md](../prompts/api.md) | ✅ / 🔀 13 apps, mypy strict, couverture 90 % | ~95 % |
| Mobile (Flutter) | `mobile/` | [mobile.md](mobile.md) | ✅ 127 écrans sur 127 | 100 % des écrans, mise en prod à préparer |
| Admin (Next.js) | `admin/` | [produit/admin.md](../produit/admin.md) | 🔀 tous les modules livrés sur `feat/complete/admin` | ~90 % |
| Site web (Next.js) | `web/` | [produit/site-vitrine.md](../produit/site-vitrine.md) | 🔀 refonte sur `feat/refonte-web` (fusionnée dans la branche admin) | ~90 % |
| Foodscan (IA photo) | `foodscanner/` | [technique/foodscan.md](../technique/foodscan.md) | ✅ déployé à part (Contabo), hors git | en production |
| Partagé (i18n, tokens) | `shared/` | [technique/i18n.md](../technique/i18n.md), [design-tokens.md](../technique/design-tokens.md) | 🚧 fr et en complets, 6 langues en repli anglais | ~60 % des traductions |
| Infra, CI, déploiement | `compose.yml`, `docker/`, `deploy/`, `.github/` | [technique/domaines.md](../technique/domaines.md) | 🚧 compose complet, CI api et web, nginx prêt | ~60 % |
| Sécurité | transversal | [technique/securite-force-brute.md](../technique/securite-force-brute.md), [controle-acces.md](../technique/controle-acces.md) | 🚧 F1 corrigée, F2 à F4 ouvertes (faibles) | ~80 % |

## Branches

| Branche | Contenu | Écart avec `main` | Action |
|---|---|---|---|
| `main` | Mobile complet, API, contrat 1.2.0 | — | — |
| `feat/complete/admin` (courante) | Modules admin, tests API au vert (90 %), fusion de `feat/refonte-web` | 42 commits d'avance | ⏳ PR vers `main` |
| `feat/refonte-web` | Landing 3D CSS, paiement Chariow, Lighthouse en CI | inclus dans `feat/complete/admin` | à fermer après la fusion |
| `origin/feat/suite-mobile` | Suite mobile | fusionnée dans `feat/refonte-web` | à supprimer |

## API (Django)

| App | Rôle | Tests | État |
|---|---|---|---|
| `accounts` | Inscription, connexion, social, MFA staff, `/me` | `test_auth`, `test_me`, `test_social` | ✅ (lier et délier en 1.2.0) |
| `nutrition` | Calculs, accueil, résumé du jour | `test_calculations`, `test_home`, `test_nutrition` | ✅ accueil en 10 requêtes, Decimal |
| `meals` | Repas, téléversements | `test_meals`, `test_uploads` | ✅ |
| `foodscan` | Pont vers le service IA, avis | `test_pure`, `test_services` | ✅ |
| `activity` | Pas, sport, résumé de la semaine | `test_activity` | ✅ |
| `programs` | Programmes, séances | `test_programs` | ✅ |
| `gamification` | Challenges, points, niveaux, récompenses | `test_gamification` | ✅ (fichier temporaire `test_probe_tmp.py` non suivi à supprimer) |
| `billing` | Stores, Chariow, droits, codes promo | `test_billing`, `test_chariow`, `test_entitlements` | ✅ |
| `content` | Plats, recettes, plantes, FAQ, légal | `test_content`, `test_content_services` | ✅ |
| `notifications` | Centre, préférences, campagnes | `test_notifications` | ✅ |
| `support` | Demandes, réponses dans le fil | `test_support` | ✅ |
| `core` | Socle, i18n, audit | `test_core_db`, `test_pure` | ✅ |

Qualité : ruff, mypy strict, migrations initiales générées, CI `api.yml` au vert.

## Admin (Next.js)

| Module (spec) | Route | État |
|---|---|---|
| Connexion et 2FA obligatoire | `(auth)/login`, `(auth)/enroll` | 🔀 |
| Tableau de bord | `(app)/` | 🔀 (vérifier les filtres pays, langue, plateforme) |
| Utilisateurs | `users`, `users/[id]` | 🔀 |
| Contenus (cycle brouillon → archivé, par langue) | `content/[type]` | 🔀 |
| Traductions (couverture par type et langue) | `translations` | 🔀 traduction automatique à relire : à vérifier |
| Avis sur les analyses | `feedback`, `feedback/[id]` | 🔀 |
| Abonnements et paiements, offres, codes promo | `billing`, `billing/plans`, `billing/promo` | 🔀 |
| Support (file, fiche, notes internes) | `support`, `support/[id]` | 🔀 modèles de réponse : à vérifier |
| Notifications et campagnes | `campaigns`, `campaigns/new`, `campaigns/[id]` | 🔀 suivi des ouvertures : à vérifier |
| Réglages (sections, quatre yeux) | `settings`, `approvals` | 🔀 |
| Équipe (invitation, rôles, 2FA) | `team` | 🔀 |
| Journal d'audit | `audit` | 🔀 |
| Tests e2e Playwright | `tests/e2e` (auth, content, users, modules) | 🔀 |
| CI GitHub Actions | `.github/workflows/` | ⏳ pas de `admin.yml` |

## Site web (Next.js)

| Page (spec) | Route | État |
|---|---|---|
| Accueil | `[locale]/` | 🔀 vrais écrans en 3D CSS |
| Fonctionnalités | `features` | 🔀 |
| Tarifs | `pricing` | 🔀 |
| Abonnement (connexion, offre, paiement, gestion, succès, échec) | `subscription/*` | 🔀 Chariow branché ; pages `mock-*` pour le développement |
| FAQ | `faq` | 🔀 |
| Contact | `contact` | 🔀 |
| Pages légales | `legal/[kind]` | 🔀 |
| Suppression de compte | `delete-account`, `delete-account/confirm` | 🔀 |
| Lien d'invitation | `i/[code]` | 🔀 |
| Crédits, 404 | `credits`, `[...rest]` | 🔀 |
| Tests (unit, contrat Prism, e2e, a11y) | `web/tests` | 🔀 |
| Lighthouse en CI | `web.yml`, `lighthouserc.json` | 🔀 |
| Bandeau cookies, mesure d'audience | — | ⏳ à vérifier |

## Infra, CI et déploiement

| Sujet | État |
|---|---|
| `compose.yml` : api, web (3000), admin (3001), minio, nginx | ✅ builds de production branchés sur l'API |
| CI api, CI web | ✅ |
| CI admin, CI mobile (GitHub Actions), Fastlane | ⏳ |
| nginx de production (`deploy/nginx`, `install.sh`) | 🚧 prêt, non déployé |
| Domaines `my-omeo.app`, `staging-api.my-omeo.app` | ✅ choisis ; déploiement staging ⏳ |
| Liens profonds `omeo://`, fichiers `.well-known` | ⏳ |
| Foodscan sur Contabo (`DEPLOIEMENT_CONTABO.md`) | ✅ |

## Blocages

| # | Sujet | Ce qui bloque | Impact | Qui |
|---|---|---|---|---|
| A-01 | OAuth Google / Apple, Health Connect / HealthKit | Identifiants par flavor | Connexion sociale et santé masquées hors mock | toi |
| C-01 | Génération Dart des `oneOf` | Générateur dart-dio | Contournement côté mobile à retirer | dev |
| S-02 | F2 : IP falsifiable sans nginx | Vérification au déploiement | Faible | dev |
| S-03 | F3 : compteur d'échecs non atomique ; F4 : step-up limité par IP | Correctifs prévus | Faible | dev |

## Avant la mise en production

| Sujet | Où | État |
|---|---|---|
| Fusion de `feat/complete/admin` dans `main` | git | ⏳ |
| Empreintes TLS de l'API | `mobile/config/*.json` : `API_PINS` | ⏳ |
| Identifiant App Store | `IOS_APP_STORE_ID` | ⏳ |
| Traductions es, pt, ar, zh, ja, de | `shared/i18n/` | ⏳ |
| Icônes, écrans de démarrage, publication stores | `mobile/` | ⏳ |
| Staging puis production (api, web, admin) | `deploy/` | ⏳ |
| Secrets de production (Chariow, stores, OpenRouter, email) | serveur | ⏳ |

## Prochaines étapes conseillées

1. Supprimer `api/apps/gamification/tests/test_probe_tmp.py`, ouvrir la PR `feat/complete/admin` → `main`.
2. Ajouter la CI admin.
3. Vérifier les points « à vérifier » de l'admin et du site face à la spec.
4. Déployer le staging (nginx, compose) et corriger F2 à cette occasion.
5. Traductions des 6 langues restantes, puis préparation des stores.

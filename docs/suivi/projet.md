# Suivi du projet Omeo : API, Mobile, Admin, Web

> Mis à jour le 11 décembre 2026, après la fusion de l'admin et du site dans `main`. Le détail écran par écran du mobile est dans [mobile.md](mobile.md).
> Les features viennent du [catalogue](../produit/01-catalogue-features.md), de [admin.md](../produit/admin.md) et de [site-vitrine.md](../produit/site-vitrine.md).
> **Mise à jour :** chaque session modifie ce fichier dans le commit qui termine une feature, avec le statut de la case concernée.

## Légende

| Statut | Signification |
|---|---|
| ✅ | Fait, dans `main` |
| 🔎 | Livré, mais un point de la spec reste à vérifier (voir la note) |
| 🚧 | En cours |
| ⏳ | À faire |
| ⛔ | Bloqué (voir [Blocages](#blocages)) |
| — | Ce pan n'est pas concerné |

## Vue d'ensemble

| Pan | Dossier | Features propres | Part dans les features transverses | État |
|---|---|---|---|---|
| API (Django) | `api/` | ✅ (force brute 🚧) | ✅ | 13 apps, mypy strict, couverture des tests 90 %, CI au vert |
| Mobile (Flutter) | `mobile/` | ✅ (mise en prod ⏳) | ✅ (⛔ social et santé hors mock) | 127 écrans sur 127 |
| Admin (Next.js) | `admin/` | ✅ (🔎 tableau de bord) | 🔎 3 points à vérifier | tous les modules, e2e Playwright |
| Web (Next.js) | `web/` | 🔎 cookies | ✅ | toutes les pages, Lighthouse en CI |

## Features transverses

Une feature est transverse quand plusieurs pans y participent. L'API calcule et décide ; les clients affichent.

| # | Feature | Prio | API | Mobile | Admin | Web | Note |
|---|---|---|---|---|---|---|---|
| T01 | Inscription email et mot de passe, vérification de l'email | P0 | ✅ | ✅ | ✅ renvoi de l'email | ✅ connexion à l'abonnement | |
| T02 | Connexion Google / Apple, lier et délier | P0 | ✅ | ⛔ A-01 | — | ✅ (mock) | identifiants OAuth à fournir |
| T03 | Mot de passe oublié et changement | P0 | ✅ | ✅ | ✅ réinitialisation par le support | — | |
| T04 | Suppression du compte et export des données | P0 | ✅ | ✅ | ✅ | ✅ page publique | |
| T05 | CGU, confidentialité, consentements versionnés | P0 | ✅ | ✅ SYS-05 | ✅ contenus | ✅ pages légales | |
| T06 | Code d'invitation et parrainage | P0 | ✅ | ✅ REF-01 | ✅ réglages | ✅ `/i/{code}` | |
| T07 | Photo analysée par l'IA (foodscan) et quotas | P0 | ✅ | ✅ | ✅ réglages du modèle | — | service IA à part, sur Contabo |
| T08 | Correction des ingrédients, avis sur une analyse | P0 | ✅ | ✅ | ✅ module Avis | — | |
| T09 | Saisie vocale et en texte | P1 | ✅ | ✅ | — | — | |
| T10 | Catalogue de plats et aliments | P0 | ✅ | ✅ | ✅ contenus | — | |
| T11 | Accueil, journal du jour, hydratation | P0 | ✅ | ✅ | — | — | |
| T12 | Progression 7 jours, puis 30 j, 90 j, 1 an (Plus) | P0/P1 | ✅ | ✅ | — | — | |
| T13 | Suivi du poids et import santé | P0 | ✅ | ⛔ A-01 | — | — | saisie manuelle faite |
| T14 | Pas, dépense, balance, résumé de la semaine | P0 | ✅ | ⛔ A-01 | — | — | saisie manuelle faite |
| T15 | Exercices en vidéo et séances guidées | P1 | ✅ | ✅ | ✅ contenus | — | |
| T16 | Programmes | P1 | ✅ | ✅ | ✅ contenus jour par jour | — | |
| T17 | Challenges validés automatiquement | P1 | ✅ | ✅ | ✅ contenus et règles | — | |
| T18 | Points, niveaux, badges, séries, récompenses | P1 | ✅ | ✅ | ✅ barème et niveaux | — | |
| T19 | Recettes, plantes, prévention | P0/P1 | ✅ | ✅ | ✅ contenus | — | |
| T20 | FAQ | P0 | ✅ | ✅ | ✅ | ✅ | |
| T21 | Traductions des contenus (8 langues) | P0 | ✅ | ✅ | ✅ traduction IA proposée, relue avant publication | ✅ | contenus de base (seeds) dans les 8 langues ; les seeds complètent les langues manquantes en base sans rien écraser. Articles du blog : fr et en |
| T22 | Abonnement Plus via les stores | P0 | ✅ | ✅ | ✅ | ✅ renvoi vers les stores | |
| T23 | Paiement sur le site (Chariow) et remboursements | P0 | ✅ | — | ✅ | ✅ | |
| T24 | Offres, prix USD, quotas, codes promo | P0 | ✅ | ✅ affichage | ✅ | ✅ tarifs | |
| T25 | Notifications push et centre | P0 | ✅ | ✅ | 🔎 campagnes (suivi des ouvertures) | — | |
| T26 | Support : contact, fil de la demande | P0 | ✅ | ✅ | 🔎 modèles de réponse | ✅ formulaire | |
| T27 | Version minimale de l'app exigée | P0 | ✅ | ✅ SYS-04 | ✅ réglages | — | |
| T28 | Langue et thème (RTL, sombre) | P0 | ✅ | ✅ | ✅ | ✅ | |

## Features propres à l'API

| Feature | État | Note |
|---|---|---|
| Calculs nutritionnels (besoins, objectifs, jauges, `over_by`) | ✅ | Decimal, accueil en 10 requêtes |
| Droits et quotas par offre (`x-entitlement`, `x-quota`) | ✅ | |
| Webhooks des stores et Pulses Chariow signées | ✅ | |
| Idempotency-Key sur les écritures | ✅ | |
| Contrôle d'accès staff : permissions, step-up MFA, quatre yeux | ✅ | |
| Journal d'audit (avant, après) | ✅ | |
| Protection contre la force brute | 🚧 | F1, F3, F4 corrigées ; F2 corrigée en dev, à vérifier au déploiement |
| Révocation des jetons sur rejeu | ✅ | |
| Téléversements (S3/MinIO), rejet conservé | ✅ | |
| Tâches Celery (on_commit) | ✅ | |
| Contrat OpenAPI 1.2.0, lint Redocly | ✅ | corps en `oneOf` envoyés par les dépôts mobiles (limite du générateur Dart, C-01 clos) |

## Features propres au mobile

| Feature | État | Note |
|---|---|---|
| File hors connexion et calcul en attente (HOM-05, SYS-02) | ✅ | |
| Caméra, viseur, permission refusée | ✅ | |
| Annuler une action (SYS-07) | ✅ | |
| Health Connect / HealthKit | ⛔ | A-01 |
| Noter l'app | ✅ | |
| Épinglage TLS de l'API | ✅ | autorités racines ISRG et GTS (Cloudflare), `lib/core/api/tls_roots.dart` |
| Liens profonds `omeo://`, App Links, Universal Links | ⏳ | |
| Icônes, écrans de démarrage, Fastlane, CI | ⏳ | |

## Features propres à l'admin

| Feature | État | Note |
|---|---|---|
| Connexion avec 2FA obligatoire | ✅ | |
| Tableau de bord | 🔎 | vérifier les filtres pays, langue, plateforme |
| Utilisateurs : recherche, fiche, suspendre, offrir des jours, remettre un quota | ✅ | |
| Données de santé masquées, consultation historisée | ✅ | |
| Cycle des contenus : brouillon, relecture, publié, archivé | ✅ | |
| Couverture des traductions par type et par langue | ✅ | |
| Équipe : invitation, rôles, 2FA, accès | ✅ | |
| Réglages par section et approbations à quatre yeux | ✅ | |
| Journal d'audit | ✅ | |
| Tests e2e Playwright | ✅ | |
| CI GitHub Actions | ✅ | `admin.yml` : traductions, contrat, lint, types, build, e2e (pas encore de tests unitaires) |

## Features propres au site web

| Feature | État | Note |
|---|---|---|
| Accueil avec les vrais écrans en 3D CSS, QR code, liens stores | ✅ | |
| Fonctionnalités, Tarifs, Crédits, 404 | ✅ | |
| Adresse par langue (`/fr`, `/en`…), arabe RTL | ✅ | |
| Pré-rendu, aperçus de partage, plan du site | ✅ | |
| Bandeau de cookies, mesure d'audience | 🔎 | à vérifier |
| Lighthouse en CI (API simulée par Prism) | ✅ | |
| Tests unit, contrat, e2e, accessibilité | ✅ | |

## Blocages

| # | Sujet | Ce qui bloque | Impact | Qui |
|---|---|---|---|---|
| A-01 | OAuth Google / Apple, Health Connect / HealthKit | Identifiants par flavor | T02, T13, T14 hors mock | toi |
| S-02 | F2 : IP falsifiable sans nginx | ✅ Ports de `compose.yml` sur 127.0.0.1 ; reste à vérifier au déploiement | Faible | dev |
| S-03 | F3 : compteur non atomique ; F4 : step-up limité par IP | ✅ Corrigées (`cache.add`/`incr`, `AuthUserThrottle`) | Faible | dev |

Levé le 2026-12-11 : C-01. Le générateur dart-dio avec json_serializable ne sait pas produire les variantes d'un `oneOf`, même avec des schémas nommés (testé). Le contournement des dépôts mobiles (analyse, achat) est conservé comme solution définitive.

## Avant la mise en production

| Sujet | Pan | État |
|---|---|---|
| Production sans staging (nginx, `compose.prod.yml`, CD par tag `vX.Y.Z-stable`, `my-omeo.app`) : plan dans [deploiement-prod.md](../technique/deploiement-prod.md), VPS audité, prérequis serveur à faire | API, Admin, Web | ⏳ |
| Secrets (Chariow, stores, OpenRouter, email) | API | ⏳ |
| Traductions es, pt, ar, zh, ja, de : interface ✅ et contenus de base ✅ ; restent la relecture par des locuteurs natifs et les articles du blog (fr, en) | tous | 🔎 |
| Épinglage TLS ✅, fiche Google Play prête (`playstore/`), publication Play Store | Mobile | ⏳ |
| CI admin | Admin | ✅ |

## Fusions

| Date | Branche → `main` | Contenu |
|---|---|---|
| 2026-12-11 | `feat/complete/admin` (avec `feat/refonte-web`) | Admin complet, refonte du site, tests API au vert |

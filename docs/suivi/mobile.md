# Suivi du développement mobile

> Mis à jour le 16 novembre 2026. Les maquettes de référence sont dans [previews/mobile/screens](../../previews/mobile/screens), et le cahier des charges dans [docs/prompts/mobile.md](../prompts/mobile.md).
> **Mise à jour :** chaque session modifie ce fichier dans le commit qui termine un écran ou un module. Elle change le statut, la branche et la date de la ligne concernée.

## Légende

| Statut | Signification |
|---|---|
| ✅ Fait | Terminé et fusionné dans `main` |
| 🔀 À fusionner | Terminé sur la branche de la session, pas encore dans `main` |
| 🚧 En cours | Commencé par la session responsable |
| ⏳ À faire | Pas commencé |
| ⛔ Bloqué | Attend une décision ou un changement externe (voir [Blocages](#blocages)) |

## Sessions

| Session | Branche | Dossier | Périmètre |
|---|---|---|---|
| Socle | `main` | `omeo/` | Socle, widgets, réseau, accueil, routeur. Terminé. |
| **A** | `mobile-a` | `omeo-mobile-a/` | Onboarding, Compte, Journal, Progression, Profil, Notifications, Support |
| **B** | `mobile-b` | `omeo-mobile-b/` | Repas et hors connexion, Plus et Parrainage, Sport et Séances, Programmes, Challenges, Récompenses, Contenus |

## Vue d'ensemble

| Module | Session | Écrans | ✅ | 🔀 | 🚧 | ⏳ |
|---|---|---|---|---|---|---|
| Accueil | Socle | 5 | 5 | | | |
| Onboarding | A | 16 | 16 | | | |
| Compte | A | 6 | 6 | | | |
| Journal | A | 4 | 4 | | | |
| Progression | A | 7 | 7 | | | |
| Profil | A | 13 | 13 | | | |
| Notifications | A | 3 | 3 | | | |
| Support | A | 4 | 4 | | | |
| Repas | B | 17 | 17 | | | |
| Plus et Parrainage | B | 7 | 7 | | | |
| Sport | B | 5 | 5 | | | |
| Séances | B | 7 | 7 | | | |
| Programmes | B | 6 | 6 | | | |
| Challenges | B | 5 | 5 | | | |
| Récompenses | B | 4 | 4 | | | |
| Recettes | B | 4 | 4 | | | |
| Plantes et Prévention | B | 4 | 4 | | | |
| États système | Socle, A, B | 10 | 10 | | | |
| **Total** | | **127** | **127** | | | |

Avancement : **127 écrans terminés sur 127 (100 %)**, tous dans `main`.

## Détail par écran

### Socle (terminé)

| Écran | Titre | Statut | Commit |
|---|---|---|---|
| HOM-01 | Accueil · journée en cours | ✅ | `9c2a11e` |
| HOM-02 | Accueil · premier jour | ✅ | `9c2a11e`, checklist `c4c7f71` |
| HOM-03 | Accueil · jour passé | ✅ | `9c2a11e` |
| HOM-04 | Accueil · objectif dépassé | ✅ | `751b782` |
| HOM-05 | Accueil · calcul en attente | ✅ | `79622b6` (file hors connexion, session B) |
| SYS-01 | Chargement (squelette) | ✅ | `9c2a11e` |
| SYS-03 | Erreur de chargement | ✅ | `9c2a11e` |
| SYS-04 | Mise à jour exigée | ✅ | `5cb8c45` |
| SYS-08 | Accueil · thème sombre | ✅ | `9c2a11e` |
| SYS-09 | Accueil · arabe (RTL) | ✅ | `9c2a11e` |

### Session A

| Écran | Titre | Statut | Branche | Commit |
|---|---|---|---|---|
| ONB-01 à ONB-16 | Démarrage, langue, bienvenue, étapes 1 à 9, code invalide, calcul et plan prêt | ✅ | `main` | `752855d` |
| ACC-01 à ACC-06 | Connexion, erreur, mot de passe oublié, lien envoyé, nouveau mot de passe, vérification de l'email | ✅ | `main` | `752855d` |
| SYS-05 | Nouvelles CGU à accepter | ✅ | `main` | `752855d` |
| HIS-01 | Journal du jour | ✅ | `main` | `a6e7b1e` |
| HIS-02 | Calendrier | ✅ | `main` | `a6e7b1e` |
| HIS-03 | Ajouter de l'eau | ✅ | `main` | `a6e7b1e` |
| HIS-04 | Journée vide | ✅ | `main` | `a6e7b1e` |
| PRO-01 | Progression · 7 jours | ✅ | `main` | `a6e7b1e` |
| PRO-02 | Progression · sel | ✅ | `main` | `a6e7b1e` |
| PRO-03 | Période réservée à Plus | ✅ | `main` | `a6e7b1e` |
| PRO-04 | Progression · vide | ✅ | `main` | `a6e7b1e` |
| PRO-05 | Autorisation santé | ✅ | `main` | `a6e7b1e` |
| PRO-06 | Suivi du poids | ✅ | `main` | `a6e7b1e` |
| PRO-07 | Nouvelle pesée | ✅ | `main` | `a6e7b1e` |
| PRF-01 à PRF-13 | Profil, corps et objectif, compte, mot de passe, santé, paramètres, langue, unités, confidentialité, déconnexion, suppression (2), noter Omeo | ✅ | `main` | `1858a5a`, lier et délier `31cb901` |
| NOT-01 à NOT-03 | Centre de notifications, aucune notification, réglages | ✅ | `main` | `d86eb51` (cloche de l'accueil branchée) |
| SUP-01 à SUP-04 | Aide et contact, formulaire, message envoyé, réponse du support | ✅ | `main` | support (réponse dans l'app `937b67f`) |

### Session B

| Écran | Titre | Statut | Branche | Commit |
|---|---|---|---|---|
| MEA-01 | Menu « + » | ✅ | `main` | `aec703b` |
| MEA-02 | Viseur photo | ✅ | `main` | `f75dcee` |
| MEA-03 | Analyse en cours | ✅ | `main` | `a7f31b2` |
| MEA-04 à MEA-07 | Ingrédients présélectionnés, confiance faible, ajout d'ingrédient, quantité, « Pas satisfait ? » | ✅ | `main` | `64a831e` |
| MEA-08 | Photo inexploitable | ✅ | `main` | `a7f31b2` |
| MEA-09, MEA-10 | Repas enregistré, avis négatif | ✅ | `main` | `2a89e49` |
| MEA-11, MEA-12 | Saisie vocale, saisie en texte | ✅ | `main` | `146ec3c` |
| MEA-13, MEA-14 | Catalogue de plats, portion | ✅ | `main` | `e61403c` |
| MEA-15 à MEA-17 | Détail, déplacement, suppression d'un repas | ✅ | `main` | `255f0d8` |
| SYS-02 | Hors connexion | ✅ | `main` | `79622b6` |
| SYS-06 | Caméra refusée | ✅ | `main` | `f75dcee` |
| SYS-07 | Annuler une action | ✅ | `main` | `255f0d8` |
| PLS-01 | Présentation d'Omeo Plus (et SYS-10 en sombre) | ✅ | `main` | `1f29fa0` |
| PLS-02, PLS-03 | Quota épuisé en Free, en Plus | ✅ | `main` | `a89d73e` |
| PLS-04 à PLS-06 | Mon abonnement, paiement en échec, historique | ✅ | `main` | `7daf424` |
| REF-01 | Parrainage | ✅ | `main` | `1f5a057`, jours de l'API `ea5f225` |
| SPO-01 à SPO-05 | Sport : aujourd'hui, ajout, fusion, balance de la semaine, analyses croisées | ✅ | `main` | `9ef27af`, résumé de la semaine `f2bdf69` |
| EXO-01 à EXO-07 | Bibliothèque, fiche, séances guidées, détail, lecteur exercice, repos, séance terminée | ✅ | `main` | `1780394` (carte du challenge lié `7056b7d` ; sans « Comment c'était ? », aucun endpoint ne le reçoit) |
| PRG-01 à PRG-06 | Programmes | ✅ | `main` | repris dans `main` le 2026-12-09 |
| CHA-01 à CHA-05 | Challenges | ✅ | `main` | repris dans `main` le 2026-12-09 |
| REW-01 à REW-04 | Récompenses | ✅ | `main` | repris dans `main` le 2026-12-09 |
| REC-01 à REC-04 | Recettes | ✅ | `main` | repris dans `main` le 2026-12-09 |
| PLA-01, PLA-02, PRV-01, PRV-02 | Plantes et prévention | ✅ | `main` | repris dans `main` le 2026-12-09 |

## Blocages

Les décisions marquées « toi » attendent une réponse de l'utilisateur.

| # | Sujet | Ce qui bloque | Impact | Qui |
|---|---|---|---|---|
| A-01 | Intégrations natives Google / Apple et Health Connect / HealthKit | Identifiants OAuth par flavor et paquet `health` à configurer | Boutons sociaux (connexion, Lier sur PRF-03) et connexion santé masqués hors mock | toi |

Levés le 2026-12-10 (contrat 1.2.0) : B-01 checklist de HOM-02, B-02 pas et synchro sur HOM-01, B-03 résumé de la semaine de SPO-04, B-04 jours du parrainage sur REF-01, B-05 doublon de CHANGES.md clos, B-06 `over_by` renvoyé par l'API, B-07 carte du challenge de EXO-07, A-02 lier et délier sur PRF-03, A-03 réponse dans le fil de SUP-04.

## Avant la mise en production

Ces valeurs à renseigner ne bloquent pas le développement.

| Sujet | Où | État |
|---|---|---|
| Épinglage TLS de l'API | `lib/core/api/tls_roots.dart` : racines ISRG X1/X2 et GTS R1/R3/R4, actif en staging et prod | ✅ stable aux renouvellements de certificats |
| Identifiant App Store | `IOS_APP_STORE_ID` | abandonné pour l'instant |
| Traductions es, pt, ar, zh, ja, de | `shared/i18n/<langue>.json` | ⏳ repli sur l'anglais |
| Icônes et écrans de démarrage, Fastlane, CI GitHub Actions | `mobile/` | ⏳ non commencés (livrables annexes) |
| Liens profonds `omeo://`, App Links et Universal Links | routeur, fichiers `.well-known` du site | ⏳ non commencés |

## Fusions

| Date | Branche → `main` | Contenu |
|---|---|---|
| 2026-11-16 | `mobile-b` | Repas (sauf MEA-04 à 07), file hors connexion, Plus, Parrainage |
| 2026-11-16 | `mobile-a` | Onboarding, Compte, SYS-05, Journal, Progression |
| 2026-11-16 | `mobile-b` | MEA-04 à 07, Sport, dépôts et moteur des Séances |
| 2026-11-16 | `mobile-b` | Séances (EXO-01 à 07) |
| 2026-12-09 | `mobile-a` | Profil, Notifications, Support, bannière ACC-06 |
| 2026-12-09 | `mobile-b` (travail non commité, repris dans `main`) | Programmes, Challenges, Récompenses, Recettes, Plantes et Prévention |

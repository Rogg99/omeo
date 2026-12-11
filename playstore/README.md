# Fiche Google Play — Omeo

Tout ce qu'il faut pour remplir la fiche de `com.steps.app.omeo` dans la Play Console.

## Contenu

| Élément | Fichier | Exigence Google Play |
|---|---|---|
| Nom de l'app | `listings/<langue>/title.txt` | 30 caractères max. |
| Description courte | `listings/<langue>/short-description.txt` | 80 caractères max. |
| Description complète | `listings/<langue>/full-description.txt` | 4 000 caractères max. |
| Notes de version | `listings/<langue>/release-notes.txt` | 500 caractères max. |
| Icône | `graphics/icon-512.png` | 512 × 512, PNG |
| Bannière | `graphics/<langue>/feature-graphic.png` | 1024 × 500, sans transparence |
| Captures téléphone (8) | `graphics/<langue>/phone/*.png` | 1080 × 1920 (9:16), 2 à 8 |

Langues : `fr-FR` (langue par défaut de la fiche) et `en-US`.

## Régénérer les visuels

Les captures viennent des maquettes (`previews/mobile`) et leurs légendes de `listings/<langue>/screenshots.json`.

```sh
node playstore/scripts/build-media.mjs
```

Le script réutilise les dépendances déjà installées dans `admin/` (Playwright) et `web/` (sharp) : lancer `pnpm install` dans ces deux dossiers au préalable.

> Les écrans des maquettes sont en français, y compris sur les captures `en-US`. Les remplacer par des captures de l'app en anglais dès qu'un build tourne.

## Champs de la Play Console

| Champ | Valeur |
|---|---|
| Catégorie | Santé et remise en forme |
| Tags | Suivi des calories, Nutrition, Remise en forme |
| E-mail de contact | support@my-omeo.app |
| Site web | https://my-omeo.app |
| Règles de confidentialité | https://my-omeo.app/legal/privacy |
| Suppression du compte (URL) | https://my-omeo.app/delete-account |
| Contient des annonces | Non |
| Achats via l'application | Oui : Omeo Plus mensuel et annuel (abonnements) |
| Public cible | 18 ans et plus |

## Questionnaire de classification

Aucune violence, aucun contenu sexuel, aucun langage grossier, aucune substance contrôlée, aucun jeu d'argent, aucune interaction entre utilisateurs (pas de communauté), pas de partage de localisation. Classification attendue : tout public (PEGI 3 / Everyone).

## Sécurité des données

Chiffrement en transit : oui. Suppression du compte : dans l'app et sur le site. Aucune donnée vendue ni partagée à des fins publicitaires.

| Type de données | Collectées | Usage |
|---|---|---|
| Nom, adresse e-mail, identifiants de compte | Oui | Gestion du compte |
| Santé : poids, taille, âge, objectifs | Oui | Fonctionnalités de l'app (objectifs caloriques) |
| Remise en forme : pas, calories dépensées, séances | Oui, totaux quotidiens seulement | Fonctionnalités de l'app (balance) |
| Photos (photos des repas) | Oui | Analyse du repas par l'IA |
| Enregistrements audio (saisie vocale) | Oui | Transcription du repas décrit |
| Historique des achats | Oui | Gestion de l'abonnement |
| Identifiants de l'appareil (jeton de notification) | Oui | Notifications |
| Plantages et diagnostics | Selon l'outil de suivi retenu | Analyse des erreurs |

À vérifier avant l'envoi : le sous-traitant d'analyse d'images (OpenRouter) reçoit les photos ; le déclarer comme « partage » s'il n'agit pas uniquement pour le compte d'Omeo.

## Health Connect

Déclaration requise dans la Play Console (Contenu de l'application → Health Connect), en lecture seule :

| Autorisation | Justification |
|---|---|
| `READ_STEPS`, `READ_DISTANCE` | Afficher l'activité du jour et valider les challenges de pas |
| `READ_ACTIVE_CALORIES_BURNED`, `READ_TOTAL_CALORIES_BURNED` | Calculer la balance entre calories consommées et dépensées |
| `READ_EXERCISE`, `READ_HEART_RATE` | Importer les séances de sport et leur intensité |
| `READ_WEIGHT` | Suivre l'évolution du poids sans saisie manuelle |

Omeo n'écrit jamais dans Health Connect. Seuls des totaux quotidiens sont envoyés au serveur.

## Autorisations sensibles

- `CAMERA` : photographier le repas.
- `RECORD_AUDIO` : saisie vocale d'un repas (Omeo Plus).

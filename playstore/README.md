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
| Captures téléphone (8 en français, 5 en anglais) | `graphics/<langue>/phone/*.png` | 1080 × 1920 (9:16), 2 à 8 |

Langues : `fr-FR` (langue par défaut de la fiche) et `en-US`.

## Régénérer les visuels

Les captures sont celles de l'app elle-même : un test Flutter la lance en mode mock (compte d'Oumar), sur un écran Android 1080 × 1920, et enregistre chaque écran dans `raw/<langue>/`. Le script les habille ensuite (cadre Android, légende de `listings/<langue>/screenshots.json`).

```sh
cd mobile && PLAY_SCREENSHOTS=1 fvm flutter test test/store --tags screenshots
cd .. && node playstore/scripts/build-media.mjs
```

Le script réutilise les dépendances déjà installées dans `admin/` (Playwright) et `web/` (sharp).

En anglais, seuls 5 écrans sont retenus : les contenus simulés des challenges, programmes et recettes n'existent qu'en français (`mobile/lib/mock/mock_language.dart`). En production, l'API les renvoie traduits : on pourra ajouter ces écrans quand le contenu anglais sera saisi.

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

Photos et enregistrements vocaux : **collectés, non partagés**. Ils sont envoyés à OpenRouter pour l'analyse, mais Google ne compte pas comme « partage » un transfert à un sous-traitant qui traite les données pour le compte de l'app. L'API impose à OpenRouter des fournisseurs de modèles qui ne conservent pas les requêtes et ne s'en servent pas pour s'entraîner (`provider.data_collection: deny`, `api/apps/foodscan/client.py`). La politique de confidentialité doit citer OpenRouter comme sous-traitant.

Tout autre fournisseur d'IA ajouté dans l'admin doit offrir la même garantie (aucune conservation, aucun entraînement), sinon la case « partagées » devient obligatoire.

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

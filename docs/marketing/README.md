# Bibliothèque de contenus marketing

> Contenus prêts à produire pour le lancement au **Cameroun** (P0 et P1), puis la croissance (P2). Le plan est dans [marketing.md](../produit/marketing.md), le moteur dans [moteur-marketing.md](../technique/moteur-marketing.md).
>
> Statut (2026-12-29) : sources rédigées en français et en anglais (le Cameroun est bilingue). Les autres langues sont déclinées dans l'admin (`marketing.messages.<code>`) au moment d'ouvrir un pays.

| Fichier | Contenu |
|---|---|
| [01-charte.md](01-charte.md) | Charte de marque, ton, banque de messages, mentions obligatoires |
| [02-videos.md](02-videos.md) | Storyboards des 5 séries et de la vidéo de lancement |
| [03-visuels.md](03-visuels.md) | Modèles du studio, posts, stories, affiches, visuels des stores |
| [04-publicite-store.md](04-publicite-store.md) | Annonces Meta et TikTok, fiche Google Play et App Store |
| [05-temps-forts-2027.md](05-temps-forts-2027.md) | Calendrier 2027 du Cameroun et kits de J-30 à J+7 |
| [06-partenaires.md](06-partenaires.md) | Messages d'approche, relances, fiches par type de partenaire |
| [07-presse-createurs.md](07-presse-createurs.md) | Dossier de presse, communiqué, brief des micro-créateurs |
| [medias/](medias/README.md) | **Pièces finies** : posts, stories, bannières, affiches PDF avec QR, vidéos MP4, crédits des photos |

## Règles de production

1. **Rien d'inventé.** Les valeurs nutritionnelles viennent de la fiche du plat dans l'app (`{kcal}`, `{proteines}`…). Les témoignages, chiffres de communauté et notes du store restent des emplacements `[À REMPLIR : …]` tant qu'il n'y a pas de source réelle et d'accord écrit.
2. **Chaque pièce passe par le studio** : `rules.check_texts` (promesses médicales, longueur, contraste). Un nouveau modèle est validé une fois par l'opérateur (🔴).
3. **Champs entre accolades** : remplis par le moteur (`{prenom}`, `{lien}`, `{code}`, `{date_fin}`, `{plat}`).
4. **Captures d'écran** : uniquement l'app réelle, sur un compte de démonstration sans donnée d'usager.
5. **Musique** : libre de droits, licence conservée (`render_music_key`). **Voix** : sous-titres obligatoires, voix de synthèse facultative.

# Visuels et affiches

> Les visuels sont produits par le studio (`studio.DEFAULT_TEMPLATES`) : `headline` (18 caractères par ligne), `body` (38 caractères par ligne), `cta`. Les titres font au plus 3 lignes, et le texte au plus 4.

## 1. Modèles du studio

| Code | Format | Couleurs | Usage |
|---|---|---|---|
| `post-dish-truth` | Post 1080² | Crème, brun, orange | Série « Ce que contient ton plat » |
| `post-true-false` | Post 1080² | Sauge, crème | « Vrai ou faux » |
| `story-moment` | Story 1080 × 1920 | Brun, crème | Temps forts |
| `poster-partner-qr` | Affiche A3 | Crème, brun, sauge, QR | Partenaires |
| `post-waitlist` | Post 1080² | Encre, crème, orange | Liste d'attente (P0) |
| `story-waitlist` | Story | Encre, crème, orange | Liste d'attente (P0) |
| `post-referral` | Post 1080² | Crème, brun, sauge | Parrainage |
| `story-promo` | Story | Brun, crème, orange | Promo à date de fin |
| `banner-store` | Bannière 1500 × 500 | Crème, brun, orange | Google Play, X, LinkedIn, site |
| `poster-waitlist-qr` | Affiche A3 avec QR | Encre, crème | Affichage en P0 (campus, salles) |

## 2. Textes prêts

### Liste d'attente (P0)

| Pièce | headline | body | cta |
|---|---|---|---|
| `post-waitlist` | L'appli qui connaît ton ndolé | Une photo de ton assiette, et Omeo te dit ce que tu manges vraiment. Bientôt au Cameroun. | Rejoins la liste d'attente |
| `story-waitlist` | Bientôt : Omeo | Pensée pour nos plats. Sois parmi les premiers à l'essayer. | Inscris-toi, lien en bio |
| `poster-waitlist-qr` | Ton plat, en une photo | Omeo reconnaît les plats camerounais et t'aide à mieux manger, sans jugement. Scanne le QR pour être prévenu du lancement. | Scanne-moi |
| EN `post-waitlist` | The app that knows your ndolé | One photo of your plate, and Omeo tells you what you really eat. Coming soon to Cameroon. | Join the waitlist |

### Série « Ce que contient ton plat » (`post-dish-truth`)

| headline | body |
|---|---|
| Ton ndolé, en vrai | {kcal} kcal et {proteines} g de protéines par portion. Les légumes verts sont là : garde-les ! |
| Ton eru, en vrai | {kcal} kcal par portion. Plein de légumes : un peu moins d'huile, et c'est parfait. |
| Ton poulet DG, en vrai | {kcal} kcal par portion. Garde le poulet et les légumes, allège côté plantain. |

`cta` : « Scanne le tien sur Omeo ». Mention en bas : « Estimation pour une portion moyenne. »

### Vrai ou faux (`post-true-false`)

`headline` : l'idée reçue ([02-videos.md § 4](02-videos.md)) · `body` : la réponse · `cta` : « Le quiz est dans Omeo ». Le carrousel tient en deux images : la question sur la première, la réponse sur la seconde.

### Parrainage (`post-referral`)

| headline | body | cta |
|---|---|---|
| Mieux manger, c'est mieux à deux | Invite un ami sur Omeo : vous gagnez chacun {jours} jours de Plus. | Ton lien est dans l'appli |

### Promo (`story-promo`)

| headline | body | cta |
|---|---|---|
| {remise} sur Omeo Plus | Avec le code {code}, jusqu'au {date_fin}. | J'en profite |

Mention obligatoire : « Offre valable jusqu'au {date_fin}, dans la limite de {plafond} utilisations. » Aucun chiffre de remise n'est écrit ici : il vient de l'offre réglée dans l'admin.

### Affiche partenaire (`poster-partner-qr`)

| Partenaire | headline | body | cta |
|---|---|---|---|
| Salle de sport | Ton entraînement commence dans l'assiette | Scanne tes repas avec Omeo. Avec le code {code}, tu as {jours} jours de Plus offerts. | Scanne le QR |
| Pharmacie | Mieux manger, au quotidien | Omeo t'aide à connaître ce que tu manges, plat local après plat local. Code {code} : {jours} jours offerts. | Scanne le QR |
| Nutritionniste | Ton suivi, entre deux rendez-vous | Note tes repas en une photo avec Omeo. Code {code} : {jours} jours offerts. | Scanne le QR |
| Entreprise | Le bien-être, aussi à la cantine | Omeo est offert aux équipes de {entreprise}. Scanne pour activer ton accès. | Scanne le QR |

Le nom d'un partenaire n'apparaît qu'après la signature de l'accord (🔴).

## 3. Visuels des stores

**Google Play** : 8 captures en 1080 × 1920, une capture réelle de l'app dans un cadre crème, avec une légende au-dessus en Nunito 800, couleur brun.

| # | Écran | Légende (FR) | Légende (EN) |
|---|---|---|---|
| 1 | Reconnaissance d'un ndolé | Une photo, ton plat reconnu | One photo, dish recognised |
| 2 | Fiche nutrition du plat | Ce que tu manges vraiment | What you really eat |
| 3 | Tableau de bord du jour | Ta journée en un coup d'œil | Your day at a glance |
| 4 | Catalogue des plats camerounais | Pensée pour nos plats | Made for our food |
| 5 | Recette | Des recettes locales plus légères | Lighter local recipes |
| 6 | Programme d'exercice | Bouge à ton rythme | Move at your pace |
| 7 | Carte de la semaine | Tes progrès, chaque semaine | Your progress, every week |
| 8 | Écran de l'abonnement Plus | Va plus loin avec Plus | Go further with Plus |

**Bannière Google Play** (1024 × 500) : fond crème, ndolé vu du dessus à droite, « Scanne. Comprends. Mange mieux. » à gauche, en brun. Aucun texte dans les 15 % du bord.

**App Store** : les mêmes captures en 1290 × 2796, sans mention de prix.

## 4. Formats d'impression

Affiche A3 : rendu en PDF à 300 dpi par le worker, avec 3 mm de fond perdu à prévoir chez l'imprimeur. Flyer A5 : même modèle réduit, QR de 3 cm au moins. Le QR mène toujours à un lien suivi `/l/{slug}`, un par partenaire et par lieu.

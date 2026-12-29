# 11 — App d'annotation des scans (« Omeo Annot »)

Petite application dédiée **uniquement aux avis humains** sur les analyses de repas. Elle sert à constituer vite une base de scans fiable (photo + plat vrai + ingrédients), qui alimente `foodscan` (`ScanReview` → `ConfusionRule`, nouvelles `DishKnowledge`) et, plus tard, le jeu d'entraînement d'un modèle spécialisé (voir [foodscan.md](../../technique/foodscan.md)).

## Workflow

```
 App Omeo (usager)                 App d'annotation                     foodscan
 ─────────────────                 ────────────────                     ────────
 1. scan d'un repas ──► résultat IA
 2. l'usager refuse (et corrige)
    ou accepte un scan peu sûr ──► 3. la file reçoit l'analyse
                                      (même pays, photo consentie)
                                   4. les annotateurs donnent leur avis
                                      (gestes, sans texte) ──────────► 5. agrégation : consensus
                                                                          ou validateur de confiance
                                                                       6. règle active (pays)
                                                                          ──► prompt des prochains scans
 8. « Votre repas a été vérifié » ◄──────────────────── 7. verdict final de l'analyse
    repas corrigé, nutriments recalculés
```

### Étapes

1. **Scan.** L'usager scanne un repas dans l'app Omeo. `foodscan` renvoie le plat, ses alternatives et sa confiance.
2. **Entrée dans la file.** Une analyse part chez les annotateurs si :
   - l'usager **refuse** le résultat (avec ou sans correction : sa correction est déjà un `ScanReview`) ;
   - ou l'usager l'accepte mais l'IA était **peu sûre** (`low_confidence`), car beaucoup d'usagers valident sans regarder.

   Condition commune : l'usager a **consenti à la conservation** de sa photo. Sans consentement, seule sa propre correction compte, la photo n'est jamais montrée.
3. **File d'annotation.** L'analyse est proposée aux annotateurs **du même pays**, mêlée à des photos de contrôle (F9). La photo est anonymisée : ni EXIF, ni information sur l'usager.
4. **Avis.** Chaque annotateur confirme, corrige (vignettes), passe ou signale une photo inexploitable. Il ne voit pas les votes des autres.
5. **Agrégation** (règles existantes de `foodscan`, avis des annotateurs peu fiables exclus) :
   - **consensus** : au moins 3 personnes distinctes du pays font la même correction, et elle représente au moins 60 % des corrections du plat ;
   - **ou validateur de confiance** : son approbation tranche immédiatement.
6. **Règle et prompt.** Une correction validée devient une `ConfusionRule` **propre au pays**, injectée dans le prompt des scans suivants. Aucun texte libre n'y entre. Un plat absent souvent proposé devient une fiche `DishKnowledge` après relecture de l'équipe. Chaque vague de règles est mesurée par `foodscan_benchmark --compare` et n'est gardée que si elle améliore la précision.
7. **Verdict de l'analyse.** Indépendamment de la règle, chaque analyse reçoit son propre verdict dès qu'elle est tranchée : par l'accord d'au moins 3 annotateurs fiables sur cette photo, ou par un validateur.
8. **Retour vers l'usager** (voir F13).

### F13 — Retour vers l'usager (app Omeo)

Quand le verdict d'une analyse de l'usager est connu :

| Cas | Ce que voit l'usager |
|---|---|
| Le verdict confirme sa correction | Notification : « Merci ! Votre correction a été confirmée. » Badge « Repas vérifié » sur le repas. Aucun changement de données. |
| Le verdict donne un autre plat que celui enregistré | Notification : « Votre repas a été vérifié : c'était plutôt de l'eru. » Dans le journal, une carte propose **Appliquer** ou **Garder ma version**. |
| L'IA avait raison (l'usager avait refusé à tort) | Pas de notification intrusive : le badge « Repas vérifié » et la proposition discrète d'appliquer le plat de l'IA. |
| Photo jugée inexploitable | Rien n'est modifié. Conseil de prise de vue à la prochaine occasion. |

Règles :
- **Jamais de modification silencieuse.** Le repas n'est corrigé que si l'usager touche **Appliquer**. Les nutriments sont alors recalculés depuis `nutrition.Food`, et les bilans du jour et de la semaine sont mis à jour.
- **Délai.** Au-delà de 7 jours, la proposition n'est plus faite (les bilans passés restent stables) : seul le badge apparaît.
- **Une seule notification** par repas, regroupée si plusieurs verdicts arrivent le même jour, et soumise aux préférences de notification de l'usager (voir [09-notifications.md](09-notifications.md)).
- **Reconnaissance.** Quand une correction de l'usager contribue à une règle, il le voit dans son profil (« 2 de vos corrections améliorent Omeo »), sans nom d'annotateur.

API côté app Omeo :
- `GET /me/analyses/{id}` expose `review_status` (`pending`, `verified`, `unusable`) et `verified_dish` ;
- `POST /me/meals/{id}/apply-verification` applique le plat vérifié et recalcule le repas ;
- événement de notification `analysis_verified`.

Données : `Analysis.review_status`, `Analysis.verified_dish_key`, `Analysis.verified_at`, `Analysis.verified_by` (`consensus` ou `validator`).

## Principes

1. **Zéro texte libre par défaut.** Chaque avis se donne par des gestes : toucher, glisser, choisir dans une liste, régler un curseur. Le clavier n'apparaît qu'en dernier recours (plat absent du catalogue), et ce texte n'entre jamais dans le prompt.
2. **Même API, mêmes outils.** Pas de backend séparé : l'app consomme l'API Omeo (contrat OpenAPI), l'auth existante, `foodscan.services` et le catalogue `nutrition` (`Food`, plats). Même stack que l'app mobile (Flutter, FVM), même design system, traductions dans `shared/i18n`.
3. **Restreinte aux avis.** Pas de journal, pas de suivi nutrition, pas d'abonnement. Une seule mission : confirmer ou corriger des analyses.
4. **Un avis = 5 secondes.** L'écran est pensé pour enchaîner : une carte, une décision, la suivante.
5. **Qualité avant volume.** Chaque annotateur est mesuré (accord avec les autres, photos de contrôle). Les avis d'un annotateur peu fiable pèsent moins ou sont écartés.

## Utilisateurs et rôles

| Rôle | Peut | Accès |
|---|---|---|
| **Annotateur** | Donner des avis sur la file, prendre des photos de ses repas | Compte invité par l'équipe, pays rattaché |
| **Validateur de confiance** (rôle `moderation`, D18) | Tout ce que fait l'annotateur, plus trancher un désaccord : son approbation crée la règle immédiatement | Staff, double authentification |
| **Référent pays** | Voir les tableaux de bord de son pays, proposer une fiche de plat | Staff |

Accès sur invitation uniquement (lien ou code), jamais en libre inscription. Un annotateur n'annote que les scans de **son pays** : les règles sont propres à un pays.

## Navigation

Trois onglets, pas plus :

1. **Aujourd'hui** — les plats qui ont reçu des avis aujourd'hui, et la file à traiter.
2. **Semaine** — la même vue sur 7 jours glissants.
3. **Moi** — ma progression, ma fiabilité, mes récompenses.

Un bouton flottant **Annoter** lance la file à tout moment.

## Features

### F1 — Vue « Plats du jour »
Grille de cartes, une par plat ayant reçu au moins un avis aujourd'hui (dans le pays de l'annotateur).

Chaque carte affiche, sans texte superflu :
- la photo représentative du plat et son nom usuel ;
- le nombre d'avis du jour (badge) ;
- une **jauge d'accord** : part de 👍 contre corrections ;
- une pastille d'état : 🟢 consensus atteint, 🟡 en cours, 🔴 désaccord fort (à trancher).

Toucher une carte ouvre F3 (détail du plat). Filtres par puces (pas de recherche texte) : *À trancher*, *Peu d'avis*, *Nouveaux plats*.

### F2 — Vue « Plats de la semaine »
Même grille sur 7 jours glissants, plus :
- une **mini-courbe** des avis par jour ;
- la **tendance** (flèche) du taux de bonnes reconnaissances de l'IA ;
- le classement des **confusions les plus fréquentes** (« Gombo → Eru ×12 »), sous forme de paires de vignettes.

Bascule *Jour / Semaine* par un sélecteur segmenté en haut de l'écran, en plus des onglets.

### F3 — Détail d'un plat
- Galerie des photos annotées du jour ou de la semaine (défilement horizontal).
- Répartition des avis en barres : *Confirmé*, *Corrigé en X*, *Corrigé en Y*.
- Règles actives (`ConfusionRule`) liées à ce plat.
- Bouton **Annoter ce plat** : lance la file filtrée sur ce plat.

### F4 — La file d'annotation (cœur de l'app)
Une carte plein écran par analyse, choisie par le serveur (F9).

En haut : la photo (zoom à deux doigts). En dessous : la prédiction de l'IA (nom + confiance en jauge).

Gestes :
| Geste | Effet |
|---|---|
| Glisser à droite / bouton ✅ | **C'est bien ce plat** (👍) |
| Glisser à gauche / bouton ❌ | **Ce n'est pas ce plat** → ouvre F5 |
| Glisser vers le haut / bouton ⏭ | **Je ne sais pas** (passe, sans pénalité) |
| Bouton 🚫 | **Photo inexploitable** : floue, pas de nourriture, plusieurs plats ambigus (choix par icônes) |

Retour haptique et animation courte à chaque décision. **Annuler** le dernier avis pendant 5 s (bandeau). Compteur de session discret (« 12 / 20 »).

### F5 — Correction du plat, sans texte
Quand l'annotateur refuse la prédiction :
1. **Les alternatives de l'IA** (`alternatives` de `ScanOutput`) en grandes vignettes photo : un toucher suffit.
2. Sinon, **les plats locaux proches** (fiches `DishKnowledge` du pays et de la région, triées par ressemblance) en grille de vignettes.
3. Sinon, **parcours par familles** à icônes : sauces, grillades, féculents, beignets, soupes, plats de rue…
4. En dernier recours seulement : « Plat absent » → champ court (80 caractères, une ligne), qui crée une **proposition de fiche** à relire par l'équipe, jamais une règle directe.

### F6 — Ingrédients et portions par manipulation
Étape facultative, proposée après la confirmation ou la correction du plat :
- liste des ingrédients détectés (`items`) en puces : toucher pour retirer, **+** pour ajouter depuis une grille d'aliments fréquents du plat (`Food`) ;
- un **curseur de masse** par ingrédient, avec des repères visuels (cuillère, louche, assiette) plutôt que des grammes à taper ;
- choix de la **taille de portion** par trois silhouettes d'assiette (petite, normale, grande).

### F7 — Photos de terrain
L'annotateur photographie ses propres repas depuis l'app :
- l'appareil photo guide le cadrage (assiette entière, lumière), avec un contrôle de netteté avant envoi ;
- la photo passe par `scan_photo`, puis l'annotateur l'annote lui-même tout de suite (il sait ce qu'il mange : c'est l'étiquette la plus fiable) ;
- consentement explicite à la conservation de la photo, une fois, avec sa durée (question ouverte n°2 de foodscan).

Objectif d'amorçage : 20 photos réelles par plat prioritaire (voir [seeding-plats.md](../../technique/seeding-plats.md)).

### F8 — Arbitrage (validateurs)
Onglet supplémentaire visible des seuls validateurs : les plats 🔴 « à trancher ».
- vue côte à côte des votes, avec la fiabilité de chaque annotateur ;
- trois boutons : **Approuver la correction** (crée la règle immédiatement), **Rejeter**, **Créer / compléter une fiche** (formulaire à listes et vignettes, l'indice visuel restant le seul texte, rédigé par l'équipe).

### F9 — Répartition intelligente de la file
Côté serveur, la file privilégie :
1. les analyses à **faible confiance** (`low_confidence`) ;
2. les plats **proches du consensus** (il manque 1 ou 2 avis) ;
3. les plats en **désaccord** ;
4. quelques **photos de contrôle** dont la réponse est connue (environ 1 sur 10), pour mesurer la fiabilité.

Garde-fous : un annotateur ne voit jamais deux fois la même analyse, ne voit pas les votes des autres avant de voter (pas d'effet de suivisme), et ne voit que les scans de son pays.

### F10 — Fiabilité de l'annotateur

**Calcul** (tâche `annotation.score_annotator`) :
- un avis est **jugé** quand on connaît la bonne réponse : photo de contrôle, ou analyse au verdict final ;
- un avis jugé est **correct** s'il donne la bonne réponse (« je ne sais pas » n'est ni correct ni faux, et ne compte pas) ;
- **score = avis corrects / avis jugés**, sur les **200 derniers avis jugés** (fenêtre glissante : un annotateur peut remonter) ;
- les photos de contrôle comptent **double** (réponse certaine) ;
- tant qu'il y a moins de 30 avis jugés, le score est affiché « en calibrage » et les avis comptent à moitié pour le consensus.

**Paliers** :

| Palier | Score | Effet |
|---|---|---|
| 🟢 Fiable | ≥ 85 % | Avis pleinement pris en compte |
| 🟡 À surveiller | 70 à 85 % | Avis pris en compte, avertissement affiché |
| 🟠 Remise à niveau | 60 à 70 % | Avis enregistrés mais **exclus du consensus et de la paie**, 20 cartes guidées à réussir pour revenir |
| 🔴 Suspendu | < 60 %, ou fraude détectée | File fermée, compte examiné par l'équipe |

Seuils réglables (`ANNOTATION_RELIABILITY_*`). Détection des réponses trop rapides, toujours identiques ou en rafale (`detect_anomalies`).

### F14 — Affichage de la fiabilité et avertissements dans l'app

**Où le score apparaît** :
- **onglet Moi** : grand cercle de score coloré selon le palier, courbe sur 4 semaines, nombre d'avis jugés, et les 3 plats où l'annotateur se trompe le plus (en vignettes, pour qu'il sache quoi revoir) ;
- **en-tête de la file** : pastille de couleur du palier, toujours visible ;
- **après chaque photo de contrôle** (une fois sur deux, pour ne pas révéler lesquelles sont des contrôles) : retour immédiat ✅ ou ❌ avec la bonne réponse en vignette.

**Avertissements** (bandeaux et notifications, jamais bloquants sauf suspension) :

| Déclencheur | Message (icône + phrase courte) |
|---|---|
| Passage en 🟡 | « Votre fiabilité baisse (78 %). Prenez le temps de bien regarder chaque photo. » + plats à revoir |
| Réponses trop rapides (5 avis sous `ANNOTATION_MIN_REVIEW_MS`) | « Vous allez trop vite. Les avis trop rapides ne sont pas payés. » |
| Réponses toujours identiques | « Vos réponses se ressemblent toutes. Utilisez « Je ne sais pas » en cas de doute. » |
| Passage en 🟠 | Écran dédié : « Vos avis ne comptent plus pour l'instant. Réussissez 20 cartes guidées pour reprendre. » |
| Suspension 🔴 | Écran bloquant avec le motif et le contact de l'équipe |
| Remontée de palier | Message positif : « Bravo, vous êtes de nouveau fiable ! » |

Chaque avertissement est **expliqué** (le chiffre et la raison) et propose une action. Pas plus d'un avertissement par jour, sauf suspension.

### F15 — Rémunération hebdomadaire

**Règle** : **0,02 USD par retour correct**, payés chaque semaine.

- **Retour correct** : avis jugé correct (F10), donné pendant que l'annotateur est 🟢 ou 🟡. Ne comptent pas : « je ne sais pas », avis trop rapides, avis donnés en 🟠 ou 🔴, avis sur des photos de contrôle de remise à niveau.
- **Semaine** : du lundi 00:00 au dimanche 23:59, heure du pays de l'annotateur.
- **Prorata** : montant = retours corrects × 0,02 USD. Exemple : 137 retours corrects = 2,74 USD. Rien n'est reporté d'une semaine à l'autre. Calcul en centimes entiers (pas de flottants) ; le montant est arrondi au centime inférieur.
- **Minimum de paiement** (`ANNOTATION_PAYROLL_MIN_PAYOUT_USD`, 1 USD par défaut) : en dessous, pour éviter que les frais de transfert dépassent le gain, le montant est **cumulé** sur le relevé suivant, jamais perdu.
- **Avis en attente** : un avis pas encore jugé (pas de verdict final) compte dans la semaine où il est **jugé**, pas celle où il est donné. L'app distingue *corrects*, *en attente* et *non comptés*.
- **Clôture** : chaque lundi, tâche `annotation.close_payroll_week` (idempotente) qui fige le relevé (`PayrollStatement`).
- **Paiement manuel, piloté par un rapport Telegram.** Omeo ne fait **aucun virement** et n'est relié à aucun service de paiement. Le relevé est calculé automatiquement, puis l'équipe paie à la main à partir du rapport du lundi (voir ci-dessous). Un relevé d'un compte suspendu est **gelé** : il apparaît dans le rapport, marqué « ne pas payer ».

#### Rapport de paie Telegram (chaque lundi à 08:00)

Tâche `annotation.send_payroll_report`, lundi 08:00 heure de Douala (Africa/Douala), envoyée par le bot d'administration sur la conversation finance (liste blanche `TELEGRAM_CHAT_IDS`, voir [bot-telegram-admin.md](../../technique/bot-telegram-admin.md)). Elle part après la clôture de la semaine et reprend **tous les comptes annotateurs**, y compris ceux à 0 USD.

Contenu :

```
💰 Paie annotateurs — semaine du 21 au 27 déc. 2026
Total à payer : 48,36 USD · 23 comptes à payer · 4 sous le minimum · 1 gelé

À PAYER
1. Awa N. (CM) · 412 retours corrects · 8,24 USD
   📱 Mobile money · MTN MoMo · +237 677 123 412 · titulaire : Awa Ngono
2. Paul E. (CM) · 250 retours corrects · 5,00 USD
   📱 Mobile money · Orange Money · +237 699 456 821 · titulaire : Paul Essomba
…
SOUS LE MINIMUM (cumulé sur la semaine suivante)
- Marie T. (CM) · 31 retours · 0,62 USD (cumul 0,62 USD)
GELÉS (ne pas payer)
- Jean K. (CM) · 310 retours · 6,20 USD · compte suspendu
SANS RETOUR CETTE SEMAINE
- Luc M. (CM) · 0 retour
```

Règles :
- **Un message par lot de 30 comptes** si la liste dépasse la taille maximale d'un message Telegram, numérotés « 1/3, 2/3… ».
- **Aucun paiement depuis Omeo, ni depuis l'admin.** Pour des raisons de sécurité, ni l'API ni l'admin n'ont de fonction de paiement (payout), ni de lien avec un service de paiement. Les transferts se font uniquement hors Omeo, à partir du rapport. Le rôle `finance` ne fait aucun payout dans l'admin : il y **enregistre** seulement le paiement fait ailleurs (voir ci-dessous).
- **Numéros mobile money en clair** dans le rapport Telegram (nécessaires pour faire le transfert). Telegram n'est pas chiffré de bout en bout pour les bots : la conversation finance reste limitée à la liste blanche.
- **Idempotente** : la tâche n'envoie qu'un rapport par semaine ; un renvoi manuel est possible depuis l'admin.
- Les montants des relevés sont **figés** à la clôture : personne ne peut les modifier. Une erreur se corrige par une régularisation sur le relevé suivant.
- Le rapport du lundi rappelle les relevés de la semaine précédente **encore non marqués payés**.

#### Marquage « payé » dans l'admin (avec preuve)

Une fois le transfert fait hors Omeo, `finance` marque le relevé **payé** dans l'admin. C'est un **enregistrement**, pas un paiement : l'admin ne déclenche aucun transfert.

Champs **obligatoires** :
- **référence de paiement** : identifiant de la transaction donné par l'opérateur mobile money (unique : une même référence ne peut pas servir pour deux relevés) ;
- **preuve de paiement en image** : capture du reçu ou du SMS de confirmation (JPEG, PNG ou WebP, 5 Mo au plus) ;
- date du paiement (par défaut aujourd'hui).

Règles :
- le montant payé est celui du relevé, non modifiable ;
- l'image est vérifiée (type réel du fichier, pas seulement l'extension), débarrassée de ses métadonnées, stockée en **privé** (jamais d'URL publique, lecture par URL signée de courte durée, rôle `finance` uniquement) ;
- double authentification récente exigée (step-up, TOTP de moins de 15 min) pour marquer payé ;
- l'action est **journalisée** (qui, quand, référence) et **irréversible** dans l'admin : une erreur se corrige par une annulation motivée, qui garde l'ancien enregistrement et sa preuve dans l'historique ;
- l'annotateur voit son relevé passer à **payé**, avec la date et la référence (pas l'image) ;
- un relevé gelé ne peut pas être marqué payé.

#### Données de paiement obligatoires (profil de l'annotateur)

Un annotateur **ne peut pas commencer à annoter** tant que son profil de paiement n'est pas complet. L'écran est le premier de l'app après l'invitation, avec des choix à toucher plutôt que du texte :

**Le seul canal de paiement est le mobile money.** Champs obligatoires :
- 📱 opérateur (liste par pays : MTN MoMo, Orange Money…) ;
- numéro de téléphone au format international, vérifié par code SMS ;
- nom complet du titulaire du compte mobile money ;
- nom légal de l'annotateur et pays ;
- case à cocher confirmant que le compte lui appartient.

Sécurité :
- les données de paiement sont **chiffrées au repos** (Fernet, comme les secrets des fournisseurs dans `core/integrations.py`) et jamais journalisées ;
- un changement d'opérateur ou de numéro demande une nouvelle vérification (code SMS), prévient l'annotateur et apparaît dans le rapport suivant avec la mention « ⚠️ coordonnées modifiées cette semaine » ;
- l'annotateur peut modifier ses données à tout moment ; l'équipe ne peut que les consulter.
- **Fraude** : un avis reconnu frauduleux après coup est retiré du relevé suivant (régularisation visible, jamais silencieuse).
- **Plafond** de sécurité par annotateur et par semaine (`ANNOTATION_PAYROLL_WEEKLY_CAP_USD`), au-delà examen manuel.

**Dans l'app (onglet Moi)** : gain de la semaine en cours (« 34 retours corrects = 0,68 USD »), avis en attente, montant cumulé sous le minimum, historique des relevés avec leur statut (à payer, payé le…, référence), numéro mobile money enregistré.

### F16 — Panneau admin : annotateurs

Nouvelle section **Annotation** dans l'admin Next (rôles `moderation` et `finance` selon l'écran).

**Liste des annotateurs** : pays, palier (pastille), score, tendance, avis de la semaine, retours corrects, gain de la semaine, statut. Filtres par pays, palier, statut. Tri par score ou volume.

**Fiche d'un annotateur** :
- courbe du score, répartition corrects / faux / « je ne sais pas » ;
- taux sur les photos de contrôle à part ;
- plats où il se trompe le plus ;
- temps médian par avis, signaux d'anomalie ;
- historique des avertissements envoyés et des changements de palier ;
- historique des relevés de paie ;
- actions : **remettre à niveau**, **suspendre**, **réactiver** (avec motif obligatoire, journal d'audit).

**Avertissements côté admin** (tableau de bord + bot Telegram) :

| Alerte | Destinataire |
|---|---|
| Annotateur passé en 🟠 ou 🔴 | `moderation` |
| Anomalie détectée (rafales, réponses identiques, vitesse) | `moderation` |
| Chute brutale du score (−15 points en une semaine) | `moderation` |
| Accord global d'un pays sous 80 % sur les contrôles | `moderation` + référent pays |
| Rapport de paie du lundi 08:00 (liste complète et canaux de paiement) | `finance` |
| Relevé au-dessus du plafond, ou relevé gelé | `finance` + `moderation` |

**Paie** : relevés de la semaine (retours corrects, montant, numéro mobile money en clair), renvoi du rapport Telegram, et **marquage payé** avec référence et preuve en image (voir F15). Aucune action de paiement, aucun numéro en clair, aucun montant modifiable. Filtres *à payer*, *payés*, *sous le minimum*, *gelés*.

### F11 — Motivation (onglet Moi)
- série de jours, objectif quotidien (ex. 30 avis), badges par plat maîtrisé ;
- classement hebdomadaire par pays (pondéré par la fiabilité, pas seulement par le volume) ;
- gain de la semaine en cours (F15) ;
- impact visible : « 3 de vos corrections sont devenues des règles cette semaine ».

### F12 — Hors ligne
La file précharge 20 cartes (photos réduites). Les avis donnés hors ligne sont mis en file et envoyés au retour du réseau, avec la règle existante « un nouvel avis sur la même analyse remplace le précédent ».

## API à prévoir

Tout passe par le contrat OpenAPI existant, sous un préfixe dédié et des permissions propres.

| Endpoint | Rôle |
|---|---|
| `GET /annotation/dishes?period=day\|week` | Plats avec avis sur la période : compteurs, jauge d'accord, état (F1, F2) |
| `GET /annotation/dishes/{key}?period=…` | Détail d'un plat : photos, répartition, règles (F3) |
| `GET /annotation/queue?dish=…&limit=20` | Prochaines cartes de la file (F4, F9) |
| `PUT /annotation/analyses/{id}/review` | Avis : `verdict` (`confirm`, `wrong_dish`, `unusable`, `skip`), `corrected_dish_key`, `unusable_reason`, `items` corrigés, `portion` |
| `GET /annotation/dishes/{key}/candidates` | Plats proches pour F5 (fiches du pays et de la région) |
| `POST /annotation/dish-proposals` | Proposition de fiche « plat absent » (F5, étape 4) |
| `GET /annotation/me/stats` | Progression, score et palier de fiabilité, plats à revoir (F10, F11, F14) |
| `GET /annotation/me/warnings` | Avertissements reçus et non lus (F14) |
| `GET /annotation/me/payroll` | Gain en cours, avis corrects / en attente / non comptés, montant cumulé sous le minimum, relevés (F15) |
| `GET /admin/annotation/annotators` · `GET …/{id}` · `POST …/{id}/status` | Liste, fiche, remise à niveau, suspension, réactivation (F16) |
| `GET /annotation/me/payout-method` · `PUT …` · `POST …/verify` | Profil de paiement obligatoire : mobile money, vérification par SMS (F15) |
| `GET /admin/annotation/payroll?week=…` · `POST …/{id}/mark-paid` (multipart : référence, date, image) · `POST …/{id}/cancel-paid` (motif) · `GET …/{id}/proof` (URL signée) · `POST …/report` | Relevés, enregistrement du paiement avec preuve, annulation motivée, renvoi du rapport Telegram (F15, F16). Aucun endpoint ne déclenche de transfert |
| `GET /annotation/arbitration` · `POST …/{id}/decision` | Arbitrage des validateurs (F8) |

Côté serveur, `PUT …/review` appelle `foodscan.services.submit_review` : le consensus et les garde-fous existants s'appliquent tels quels. Prérequis communs avec l'app principale : `corrected_dish_label` dans `FeedbackInput` et le motif `wrong_dish` (question ouverte n°1 de foodscan).

## Données à ajouter

- `ScanReview` : `source` (`app`, `annotation`), `verdict`, `unusable_reason`, `duration_ms` (détection des réponses trop rapides), `is_control`.
- `Annotator` : utilisateur, pays, fuseau, score de fiabilité, palier, nombre d'avis jugés, statut (actif, en remise à niveau, suspendu), date d'invitation.
- `PayoutMethod` : annotateur (un seul actif), opérateur mobile money, numéro chiffré, nom du titulaire, nom légal, pays, vérifié le, modifié le.
- `ScanReview` (suite) : `judged_at`, `is_correct`, `payable` (calculé au jugement, selon le palier au moment de l'avis).
- `ReliabilitySnapshot` : score et palier par annotateur et par jour (courbes F14, F16).
- `AnnotatorWarning` : annotateur, type, valeurs (score, seuil), envoyé le, lu le.
- `PayrollStatement` : annotateur, semaine, retours corrects, montant en centimes USD, cumul entrant et sortant (sous le minimum), régularisations, statut (`to_pay`, `below_minimum`, `paid`, `frozen`), numéro mobile money au moment de la clôture. Montants immuables après la clôture.
- `PayoutRecord` : relevé, référence de paiement (unique), date du paiement, image de preuve (stockage privé), enregistré par, enregistré le, annulé (par, le, motif). Jamais supprimé.
- `ControlSample` : analyse de référence avec sa réponse attendue.
- `DishProposal` : libellé nettoyé, photo, auteur, statut de relecture.

## Automatisation par workers

Tout le circuit tourne sans intervention humaine, en dehors des avis eux-mêmes et de l'arbitrage. Chaque étape est une **tâche Celery**, déclenchée par un événement (après `transaction.on_commit`, jamais avant l'écriture en base) ou par Celery Beat. Les humains n'interviennent que là où leur jugement est la donnée.

### Chaîne de tâches

```
 app Omeo                    workers                                               effets
 ────────                    ───────                                               ──────
 scan ──────► [ai]       meals.run_analysis (existe)
 refus / faible confiance
      ──────► [annot]    annotation.enqueue_analysis ─────────────────────────► carte dans la file
 avis annotateur
      ──────► [annot]    annotation.process_review ──┬─► score_annotator
                                                     ├─► decide_analysis ──────► verdict de l'analyse
                                                     │        └─► [notif] notify_user_verdict ─► notification F13
                                                     └─► foodscan.rebuild_rules(pays) ─► ConfusionRule (inactive, « candidate »)
 Beat                    foodscan.benchmark_candidates ─► activation si gain, sinon rejet
 Beat                    annotation.* (maintenance, voir plus bas)
```

### Tâches déclenchées par événement

| Tâche | File | Déclencheur | Rôle |
|---|---|---|---|
| `meals.run_analysis` | `ai` | scan de l'usager | Existe déjà : appelle `foodscan.scan_photo`, enregistre `Analysis` |
| `annotation.enqueue_analysis` | `annot` | fin de `run_analysis` avec `low_confidence`, ou feedback négatif de l'usager | Vérifie le consentement photo et le pays, crée l'`AnnotationItem` avec sa priorité (F9). Sans consentement : seule la correction de l'usager est transmise à `submit_review` |
| `annotation.prepare_media` | `media` | création de l'`AnnotationItem` | Produit une copie anonymisée de la photo (EXIF retiré, 1 280 px + vignette 320 px), URL signée à durée courte |
| `annotation.process_review` | `annot` | `PUT /annotation/analyses/{id}/review` | Enregistre l'avis via `submit_review`, puis enchaîne les trois tâches suivantes |
| `annotation.score_annotator` | `annot` | avis sur une photo de contrôle, ou verdict final connu | Met à jour la fiabilité ; sous le seuil, passe l'annotateur « en remise à niveau » et retire ses avis du calcul |
| `annotation.decide_analysis` | `annot` | chaque avis | Si 3 annotateurs fiables sont d'accord : verdict `verified` ; si désaccord fort après N avis : envoi en arbitrage (F8) ; si 3 « inexploitable » : `unusable` |
| `foodscan.rebuild_rules` | `annot` | verdict ou décision de validateur | `rebuild_confusion_rules(country=…)` (idempotent). Une règle issue du consensus naît **candidate** (inactive) ; une règle de validateur est active tout de suite |
| `notifications.notify_user_verdict` | `notif` | verdict final | Applique la grille de F13 (regroupement par jour, préférences, limite de 7 jours) |
| `meals.apply_verification` | `default` | l'usager touche **Appliquer** | Change le plat, rapproche les `items` de `Food`, recalcule le repas puis les bilans du jour et de la semaine |
| `annotation.notify_arbitration` | `notif` | analyse envoyée en arbitrage | Prévient les validateurs du pays (admin et bot Telegram) |

### Tâches planifiées (Celery Beat)

| Tâche | Fréquence | Rôle |
|---|---|---|
| `foodscan.benchmark_candidates` | chaque nuit, 02:30 | Passe le jeu de test du pays avec et sans les règles candidates (`foodscan_benchmark --compare`). Gain top-1 ≥ 0 et pas de régression sur les autres plats : la règle devient active. Sinon : rejetée, et signalée aux validateurs |
| `annotation.refresh_dish_stats` | toutes les 10 min | Agrège les compteurs du jour et de la semaine par plat et par pays (vues F1, F2, F3), dans une table dédiée pour que les écrans ne calculent rien |
| `annotation.reprioritize_queue` | toutes les 15 min | Recalcule les priorités : plats proches du consensus, désaccords, ancienneté |
| `annotation.inject_controls` | toutes les heures | Maintient environ 1 photo de contrôle sur 10 dans chaque file de pays |
| `annotation.expire_items` | chaque jour, 01:30 | Ferme les analyses sans verdict après 14 jours (statut `expired`) ; plus de proposition F13 après 7 jours |
| `annotation.detect_anomalies` | toutes les heures | Réponses trop rapides, toujours identiques, rafales : suspension automatique et alerte |
| `annotation.propose_dishes` | chaque jour, 03:00 | Regroupe les « plat absent » proches (trigram) ; au-delà de 5 propositions distinctes, crée une `DishProposal` à relire |
| `annotation.close_payroll_week` | chaque heure le lundi (par fuseau) | Clôt la semaine des annotateurs dont le lundi 00:00 local est passé : compte les retours corrects payables, calcule le montant (0,02 USD par retour correct), le cumul sous le minimum et les régularisations ; crée le `PayrollStatement` ; gèle les comptes suspendus |
| `annotation.send_payroll_report` | lundi 08:00 (Africa/Douala) | Rapport de paie Telegram : liste complète des comptes, montants, numéros mobile money en clair, sous le minimum, gelés, relevés de la semaine précédente non marqués payés |
| `annotation.send_warnings` | toutes les heures | Compare palier et signaux aux seuils, crée les `AnnotatorWarning` (au plus un par jour, sauf suspension), notifie l'annotateur (F14) et l'admin (F16) |
| `annotation.snapshot_reliability` | chaque jour, 00:30 | Fige score et palier du jour pour les courbes |
| `annotation.daily_report` | chaque jour, 22:00 | Bilan au bot Telegram : avis du jour, file restante, règles activées ou rejetées, annotateurs suspendus |
| `annotation.purge_media` | chaque jour, 04:00 | Supprime les photos dont la durée de conservation consentie est dépassée, ou dont l'usager a retiré son consentement |

### Règles de robustesse

- **Idempotence partout.** Chaque tâche peut être rejouée sans effet de bord : clé unique `(analysis, annotator)` pour les avis, verrou par analyse pour `decide_analysis`, `rebuild_rules` déjà idempotent.
- **Déclenchement après commit.** Une tâche ne part qu'après `transaction.on_commit`, pour ne jamais lire une donnée non encore écrite.
- **Files séparées.** `ai` (appels payants et lents) ne bloque jamais `annot` (rapide) ni `notif`. Routage dans `CELERY_TASK_ROUTES`, un worker par file en production, concurrence réglée par file.
- **Nouvelles tentatives** avec délai croissant sur les erreurs temporaires (réseau, fournisseur IA) ; au-delà, l'élément passe en `failed` et une alerte part, sans boucle infinie.
- **Coupe-circuit.** Si le fournisseur IA échoue, `benchmark_candidates` est reporté et aucune règle n'est activée « à l'aveugle ».
- **Garde de volume.** Si une règle est activée, puis que le taux de corrections sur ce plat remonte au benchmark suivant, elle est désactivée automatiquement (et, comme toute règle désactivée, jamais réactivée par le calcul sans validateur).
- **Observabilité.** Durée, échecs et longueur de chaque file exposés à la supervision ; alerte si la file `annot` dépasse un seuil ou si aucun avis n'arrive pendant 24 h dans un pays actif.

### Réglages

| Réglage | Défaut | Rôle |
|---|---|---|
| `ANNOTATION_VERDICT_MIN_AGREE` | 3 | annotateurs fiables d'accord pour un verdict d'analyse |
| `ANNOTATION_ARBITRATION_AFTER` | 6 | avis sans accord avant envoi en arbitrage |
| `ANNOTATION_RELIABILITY_GOOD` | 0,85 | seuil du palier 🟢 |
| `ANNOTATION_RELIABILITY_MIN` | 0,7 | sous ce seuil (🟠), les avis ne comptent plus ni pour le consensus ni pour la paie |
| `ANNOTATION_RELIABILITY_SUSPEND` | 0,6 | sous ce seuil, suspension |
| `ANNOTATION_RELIABILITY_WINDOW` | 200 | avis jugés pris en compte |
| `ANNOTATION_CALIBRATION_MIN` | 30 | avis jugés avant un score définitif |
| `ANNOTATION_PAYROLL_RATE_USD` | 0,02 | montant par retour correct |
| `ANNOTATION_PAYROLL_MIN_PAYOUT_USD` | 1,00 | en dessous, le montant est cumulé sur le relevé suivant |
| `ANNOTATION_PAYROLL_WEEKLY_CAP_USD` | 15 | plafond hebdomadaire avant examen manuel |
| `ANNOTATION_CONTROL_RATIO` | 0,1 | part de photos de contrôle dans la file |
| `ANNOTATION_ITEM_TTL_DAYS` | 14 | fermeture d'une analyse sans verdict |
| `ANNOTATION_USER_APPLY_DAYS` | 7 | délai pour proposer **Appliquer** à l'usager |
| `ANNOTATION_MIN_REVIEW_MS` | 800 | sous cette durée, un avis est suspect |

## Sécurité et confidentialité

- Comptes sur invitation, rattachés à un pays, révocables à tout moment.
- Les photos affichées aux annotateurs sont **sans métadonnées** (EXIF retiré, déjà fait par `images.py`) et ne portent aucune information sur l'utilisateur qui les a prises.
- Seules les photos dont l'auteur a consenti à la conservation entrent dans la file.
- Aucun texte d'annotateur n'entre dans le prompt sans relecture de l'équipe.
- Quotas par compte et limitation de débit sur `PUT …/review`.

## Mesure du succès

| Indicateur | Cible V1 |
|---|---|
| Temps médian par avis | ≤ 5 s |
| Part des avis donnés sans clavier | ≥ 95 % |
| Plats prioritaires du Cameroun avec 20 photos annotées | 100 % en 4 semaines |
| Accord des annotateurs sur les photos de contrôle | ≥ 85 % |
| Gain top-1 de `foodscan_benchmark --compare` | mesuré à chaque vague de règles |

## Lots de livraison

1. **Lot 1 — file minimale** : invitation, F4, F5 (étapes 1 à 3), `PUT …/review`, F9 sans contrôle.
2. **Lot 2 — vues du jour et de la semaine** : F1, F2, F3.
3. **Lot 3 — qualité** : photos de contrôle, F10, F8 arbitrage.
4. **Lot 4 — enrichissement** : F6 ingrédients, F7 photos de terrain, F11 motivation, F12 hors ligne.
5. **Lot 5 — retour vers l'usager** : F13 dans l'app Omeo (verdict, notification, Appliquer).
6. **Lot 6 — avertissements et anomalies** : F14 (avertissements `AnnotatorWarning`, `send_warnings`, au plus un par jour sauf suspension ; courbe sur 4 semaines par `snapshot_reliability` ; `GET /annotation/me/warnings`), `detect_anomalies` (trop rapide, réponses identiques, rafales), `expire_items` (14 jours), préchargement complet de la file (F12). Avant la paie : un avis trop rapide ou frauduleux n'est pas payé.
7. **Lot 7 — paie hebdomadaire** : F15 (profil mobile money obligatoire vérifié par SMS et chiffré, `close_payroll_week` et `PayrollStatement` en centimes, minimum cumulé, plafond, gel des suspendus, rapport Telegram du lundi 08:00, gain et relevés dans l'onglet Moi). À livrer avant le premier lundi de campagne rémunérée.
8. **Lot 8 — panneau admin** : F16 (liste et fiche des annotateurs, remise à niveau, suspension, réactivation, nomination des validateurs, écran de paie avec marquage « payé » sur référence et preuve, annulation motivée, alertes au bot).
9. **Finitions (hors lots)** : contrôle de netteté avant envoi, galerie en plein écran, notifications F13 regroupées par jour, ingrédients et portion corrigés proposés à l'usager.

**État du lot 1 (API, 2026-12-28)** : app Django `annotation`, contrat 1.9.0.
- Invitation : code à usage unique de 10 caractères, rattaché à un pays, valable 14 jours, créé par `moderation` (`/admin/annotation/invitations`) ; seule son empreinte est stockée.
- Entrée dans la file : analyse photo peu sûre, ou avis 👎 de l'usager, **si l'usager a donné le consentement `photo_training`** (nouveau, facultatif). Le retirer sort ses analyses de la file et supprime les copies de photos.
- Photo : copie ré-encodée sans métadonnées (1 280 px + vignette 320 px), clé sans lien avec l'usager, URL signées.
- F5 étapes 1 à 3 : alternatives de l'IA, puis fiches `DishKnowledge` du pays et de la région (nouveau champ `family` pour le parcours par icônes). Aucune clé hors de ces listes n'est acceptée.
- Verdict provisoire (sans fiabilité, en attendant le lot 3) : 3 réponses identiques tranchent l'analyse (`verified` ou `unusable`) ; 6 avis sans accord la passent `disputed` (arbitrage F8).
- Reste à faire pour clore le lot 1 : l'écran de consentement `photo_training` dans l'app Omeo, et le client d'annotation (question ouverte n°1).

**État du lot 2 (2026-12-28)** : contrat 1.10.0, `GET /annotation/dishes` et `GET /annotation/dishes/{key}`.
- Calculé sur les avis des annotateurs du pays (les 👍/👎 des usagers ne comptent pas). « Aujourd'hui » commence à minuit dans le fuseau du téléphone (paramètre `tz`) ; « Semaine » = 7 jours glissants.
- État d'un plat : *consensus* si toutes ses analyses de la période sont tranchées, *à trancher* si l'une est en arbitrage, *en cours* sinon. *Nouveau* : premier avis sur ce plat dans la période.
- Semaine : avis par jour, part des avis qui confirment l'IA et écart en points avec les 7 jours précédents, 5 confusions les plus fréquentes.
- Filtre *Peu d'avis* : moins de 3 avis (seuil d'un verdict). Les filtres s'appliquent dans l'app.
- App : onglets Aujourd'hui, Semaine, Moi, bouton flottant **Annoter** ; le détail d'un plat lance la file filtrée sur ce plat. Le sélecteur segmenté Jour / Semaine n'a pas été ajouté : il ferait doublon avec les onglets.
- Restent hors lot 2 : la galerie ne s'agrandit pas encore en plein écran.

**État du lot 3 (2026-12-28)** : contrat 1.11.0, `GET /annotation/arbitration`, `POST /annotation/arbitration/{id}/decision`, fiabilité dans `GET /annotation/me` et retour de contrôle dans la réponse de `PUT …/review`.
- Consensus pondéré : un avis pèse 1 (🟢 🟡), 0,5 en calibrage, 0 en remise à niveau ou suspendu. Verdict quand une réponse atteint 3 ; arbitrage quand le **poids** total atteint 6 sans accord (en calibrage, il faut donc 12 avis).
- Jugement : une analyse tranchée (consensus ou validateur) rend ses avis justes ou faux ; « je ne sais pas » n'est pas jugé. `score_annotator` calcule le score sur les 200 derniers avis jugés, contrôles comptés double, puis le palier ; un changement de palier est journalisé, `suspended` ferme la file.
- Photos de contrôle : une analyse tranchée à l'unanimité ou par un validateur devient contrôle (`ControlSample`). Environ 1 carte sur 10 dans la file, sans marque distinctive ; l'avis est jugé tout de suite et ne compte ni pour le verdict, ni pour les règles, ni pour les vues des plats. Retour ✅/❌ une fois sur deux environ (`ANNOTATION_CONTROL_FEEDBACK_RATE`).
- Remise à niveau 🟠 : la file ne sert que des contrôles, avec retour à chaque carte. 20 réussis (`ANNOTATION_RETRAIN_CARDS`) : le score repart de zéro, en calibrage.
- Arbitrage F8 : validateurs = annotateurs avec `is_validator` (nommés par l'équipe : pas encore d'écran admin, à faire avec F16). Choix limité au plat de l'IA, aux plats votés ou à « inexploitable » ; une correction retenue crée sa règle active, les corrections contraires sont rejetées. Le bouton « Créer / compléter une fiche » n'est pas fait (fiche rédigée par l'équipe).
- App : pastille du palier en tête de série, bandeau de remise à niveau, retour de contrôle affiché 4 s, carte Fiabilité dans Moi (score, palier, avis jugés), écran bloquant de suspension, onglet Arbitrage pour les validateurs.
- Restent pour F14 : courbe sur 4 semaines, plats à revoir, avertissements (`AnnotatorWarning`, `send_warnings`), détection des anomalies (`detect_anomalies`), instantanés (`snapshot_reliability`).

**État du lot 4 (2026-12-28)** : contrat 1.12.0, `GET /annotation/analyses/{id}/foods`, `POST /annotation/field-photos`, `GET /annotation/me/stats` ; `items` sur la carte, `items` et `portion` dans l'avis.
- F6 : après Oui ou Non, une feuille facultative montre les ingrédients du scan (toucher la croix pour retirer), une grille « + » d'aliments fréquents du plat (scan, composition de la fiche, autres scans du même plat du pays ; publiés seulement), un curseur de masse avec repères cuillère, louche, assiette, et trois tailles de portion. Gardés sur l'avis (`ScanReview.items`, `portion`) ; pas encore utilisés par les règles ni par le repas de l'usager (lot 5).
- F7 : photo prise ou choisie (2 048 px, JPEG), plat choisi dans les fiches du pays, portion. Consentement `photo_training` demandé une fois, au premier envoi. Scan habituel, **hors quota** ; à la fin du scan, l'analyse entre dans la file (raison `field`) et le plat de l'auteur y compte comme son avis. 20 photos par jour au plus. Pas de contrôle de netteté avant envoi : une photo floue est signalée « inexploitable » par les autres annotateurs.
- F11 : onglet Moi, objectif du jour (30 avis), série de jours, avis corrects de la semaine, corrections devenues règles, plats maîtrisés (20 avis jugés et 90 % de justes), plats à revoir, classement du pays de la semaine (avis corrects × fiabilité, prénom et initiale). Le gain de la semaine arrive avec F15.
- F12 : les avis non envoyés (coupure réseau, app fermée, fenêtre d'annulation) sont gardés dans un fichier privé de l'app et renvoyés à la série suivante ; un bandeau compte les avis en attente. La file n'est pas encore préchargée en entier (photo suivante seulement) : une série commencée hors ligne ne s'affiche pas.

**État du lot 5 (2026-12-29)** : contrat 1.13.0, `POST /me/meals/{id}/apply-verification`, `POST /me/meals/{id}/keep-verification`, `GET /me/contributions` ; `verification` sur le repas, `review_status` et `verified_dish` sur l'analyse ; préférence de notification `meal_verifications`.
- F13 : l'analyse passe « en cours de vérification » à son entrée dans la file, puis « vérifiée » ou « inexploitable » au verdict (consensus ou validateur). Correction confirmée : « Merci ! Votre correction a été confirmée. » ; autre plat : « c'était plutôt X » et offre Appliquer / Garder ma version dans le détail du repas ; IA confirmée : badge seul, sans notification ; inexploitable : rien. Une notification par repas (pas encore regroupée par jour). « Appliquer » refait les ingrédients sur la fiche du plat vérifié (rapprochée une fois du catalogue ; sans fiche, pas d'offre), à la même portion, et n'est plus proposé après 7 jours (`ANNOTATION_USER_APPLY_DAYS`). Retirer le consentement efface les vérifications en attente.
- App Omeo : interrupteur `photo_training` dans Confidentialité, avec le nombre de corrections confirmées. Les ingrédients et la portion corrigés par les annotateurs (F6) ne sont pas encore proposés à l'usager.

**État du lot 6 (2026-12-29)** : contrat 1.14.0, `GET /annotation/me/warnings`, `POST /annotation/me/warnings/read` ; `suspended_reason` sur l'annotateur, `reliability_history` dans les statistiques.
- F14 : avertissements `AnnotatorWarning` créés au changement de palier (🟡, 🟠, 🔴, remontée) et par `detect_anomalies` (chaque heure) : 5 avis sous `ANNOTATION_MIN_REVIEW_MS` (2 s, « je ne sais pas » exclus) dans l'heure, 30 réponses identiques d'affilée. Au plus un par 24 h, sauf suspension. Une rafale (`ANNOTATION_BURST_MAX`, 150 avis en 10 min) suspend le compte (motif `anomaly`, journal d'audit). Passage en 🟠 ou 🔴 et rafale : alerte modération au bot. Pas de tâche `send_warnings` séparée : l'avertissement part au moment où le palier change.
- App : bandeau du dernier avertissement non lu (file et onglet Moi), expliqué par ses chiffres, « J'ai compris » le marque lu ; pas de push (l'app d'annotation n'a pas encore de jetons). Écran de suspension avec son motif et le contact de l'équipe. Courbe du score sur 28 jours (`snapshot_reliability`, chaque nuit à 00:30, fige la veille).
- `expire_items` (chaque jour, 01:30) : analyses sans verdict après 14 jours (`ANNOTATION_EXPIRE_DAYS`) fermées en `expired`, copies de photo supprimées, vérification annoncée à l'usager retirée.
- F12 : toutes les photos de la série sont préchargées à son ouverture (en mémoire) ; une coupure en cours de série ne bloque plus les cartes suivantes. Une série ouverte hors ligne, ou après redémarrage de l'app, ne s'affiche toujours pas (les URL de photo sont signées et expirent).
- Les avis trop rapides sont repérés (`duration_ms`) ; leur exclusion de la paie se fait au lot 7.

**État du lot 7 (2026-12-29)** : contrat 1.15.0, `GET/PUT /annotation/me/payout-method`, `POST …/verify`, `POST …/resend`, `GET /annotation/me/payroll` ; `payout_ready` sur l'annotateur ; file, avis et photos de terrain répondent 403 `payout_method_required` sans profil vérifié.
- Profil : opérateur parmi ceux du pays (`ANNOTATION_PAYOUT_OPERATORS`), numéro E.164, titulaire, nom légal, case « le compte m'appartient ». Numéro et noms chiffrés (Fernet), seul un numéro masqué revient à l'app. Code SMS à 6 chiffres, 10 min, 5 essais, 5 codes par jour ; un nouveau numéro ou opérateur attend son code, l'ancien reste valable jusque-là, et le changement est signalé dans le rapport de la semaine.
- **SMS** : aucun fournisseur n'est branché. `SMS_BACKEND=console` (développement : le code part dans le journal), `disabled` en production (503 `sms_unavailable`). À brancher avant la campagne : sans SMS, aucun annotateur ne peut compléter son profil.
- Relevés `PayrollStatement` figés par `close_payroll_week` (chaque heure, idempotente) dès que le lundi 00:00 du fuseau du compte est passé : retours corrects jugés dans la semaine, donnés en 🟢 ou 🟡 (palier gardé sur l'avis, `reviewer_tier`) et pas trop rapides, × 2 centimes ; cumul sous 1 USD reporté, plafond (`ANNOTATION_PAYROLL_WEEKLY_CAP_CENTS`, 50 USD) signalé à la finance, relevés gelés pour les comptes suspendus. Les avis en calibrage et le plat de l'auteur d'une photo de terrain ne sont pas payés.
- Rapport Telegram du lundi 08:00 (Douala) vers `TELEGRAM_FINANCE_CHAT_IDS` (à défaut `TELEGRAM_CHAT_IDS`) : à payer avec opérateur, numéro et titulaire en clair, sous le minimum, gelés, sans retour ; lots de 30 comptes ; un seul par semaine (`PayrollReport`). Les numéros ne sont écrits ni dans les alertes ni dans les journaux.
- App : écran du profil avant la première série (choix d'opérateur à toucher, code SMS), carte « Mes gains » dans l'onglet Moi (semaine en cours, en attente, non comptés, cumul, 12 derniers relevés, numéro masqué et « Modifier »).
- Pour le lot 8 : marquage « payé » avec référence et preuve, rappel des relevés non payés dans le rapport, régularisations (fraude), renvoi manuel du rapport.

**État du lot 8 (2026-12-29)** : contrat 1.16.0, `GET /admin/annotation/annotators`, `GET …/annotators/{id}`, `POST …/status`, `POST …/adjustments`, `GET /admin/annotation/payroll`, `POST …/payroll/proof-uploads`, `POST …/payroll/{id}/mark-paid`, `POST …/cancel-paid`, `GET …/proof`, `POST …/payroll/report` ; statut de relevé `paid` ; permissions `annotation.payroll_view` et `annotation.payroll_manage` (rôle finance, step-up pour marquer ou annuler).
- Admin « Annotateurs » (modération) : liste filtrable par pays, palier, statut et recherche, triée par score, volume ou ancienneté ; fiche avec courbe sur 4 semaines, répartition des avis, accord sur les contrôles, plats les plus ratés, temps médian, avertissements, historique (paliers et actions de l'équipe), relevés et profil de paiement masqué. Remise à niveau, suspension, réactivation, nomination ou retrait de validateur, toujours avec un motif journalisé.
- Admin « Paie des annotateurs » (finance) : semaine par semaine (par défaut la dernière close), totaux à payer et payés, filtre par statut. « Marquer payé » : référence unique de la transaction, date, capture du reçu envoyée par URL présignée dans le bucket privé ; l'API vérifie le type réel et ré-encode en JPEG sans métadonnées ; montant non modifiable. Annulation motivée : l'ancien enregistrement et sa preuve restent. Preuve consultable 2 minutes, consultation journalisée. Renvoi manuel du rapport. Omeo ne fait aucun transfert.
- Régularisations (`PayrollAdjustment`, en cents, ± 50 USD) appliquées au prochain relevé ; un total négatif est reporté sur la semaine suivante.
- Rapport du lundi : section « semaines précédentes non marquées payées ».
- Alertes (catégorie modération) : chute de score d'au moins 15 points en 7 jours, accord d'un pays sous 80 % sur les contrôles (7 jours, au moins 20 contrôles jugés), en plus des suspensions et du plafond.
- Numéros toujours masqués dans l'admin ; ils ne sont en clair que dans le rapport Telegram de la finance.

F15 (paie) doit être prêt **avant le premier lundi de campagne rémunérée**.

## Questions ouvertes

1. App séparée, ou mode « annotation » caché dans l'app principale (moins de maintenance, même binaire) ?
2. Paiement des annotateurs : frais de transfert à la charge de qui, cadre légal et fiscal par pays (statut de l'annotateur).
3. Conversion des 2 USD en monnaie locale : taux du jour de la clôture, ou taux fixé par l'équipe ?
4. Faut-il montrer aux annotateurs le consensus après leur vote (pédagogique) ou jamais (risque d'influence sur les votes suivants) ?

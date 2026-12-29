# Temps forts 2027, Cameroun

> Les codes sont ceux de `apps/marketing/calendar.py`. Les dates lunaires (Ramadan, Aïd, Tabaski, Mawlid) sont des estimations du moteur, à confirmer selon l'observation de la lune. Les vœux religieux ne partent qu'aux usagers qui ne les ont pas coupés. Deux temps forts au plus actifs à la fois pour un usager.

## 1. Calendrier

| Date (2027) | Code | Temps fort | Poids | Pièces | Promo |
|---|---|---|---|---|---|
| 1er janv. → 31 janv. | `new_year` | Reprise : « Nouvelle année, nouveaux réflexes » | Fort | Vidéo de lancement, défi de 21 jours, story | Oui, la 2ᵉ plus forte de l'année |
| 4 févr. | `world_cancer_day` | Journée contre le cancer | Moyen | Post de prévention (🔴 opérateur) | Non |
| 8 févr. → 9 mars | `ramadan` | Ramadan | Fort | Kit Ramadan (§ 2.2) | Douce, sans pression |
| 11 févr. | `cm_youth_day` | Fête de la jeunesse | Moyen | Défi sport « 11 minutes pour le 11 » | Offre étudiants |
| 14 févr. | `valentine` | Saint-Valentin | Faible | Post « Cuisinez léger à deux » | Parrainage mis en avant |
| fin févr. | — | Course de l'Espoir du mont Cameroun | Moyen | Programme de préparation, partenariat avec l'organisateur s'il y a accord | Non |
| 4 mars | `world_obesity_day` | Journée de l'obésité | Moyen | Post sans stigmatisation (🔴) | Non |
| 8 mars | `womens_day` | Journée des femmes | Moyen | Story sur la santé des femmes, sans pagne de marque réelle | Non |
| 10 mars | `eid_al_fitr` | Aïd el-Fitr | Fort | Vœux, recettes de fête plus légères | Non |
| 22 mars | `world_water_day` | Journée de l'eau | Faible | Défi hydratation de 7 jours | Non |
| 28 mars | `easter` | Pâques | Moyen | Vœux, recette | Non |
| 6 avril | `sport_day` | Journée du sport | Moyen | Exercice du jour en série de 5 | Non |
| 7 avril | `world_health_day` | Journée de la santé | Moyen | Vidéo « Vrai ou faux » spéciale | Non |
| 16 mai | `tabaski` | Tabaski | Fort | Kit Tabaski (§ 2.3) | Non |
| 17 mai | `hypertension_day` | Journée de l'hypertension | Moyen | Post sel et cuisine (🔴, mention santé) | Non |
| 20 mai | `cm_national_day` | Fête nationale | Fort | Kit Fête nationale (§ 2.4) | Petite offre « 20 mai » |
| 5 juin | `environment_day` | Journée de l'environnement | Faible | Post produits de saison et du marché | Non |
| CAN, selon le calendrier officiel | — | Grande compétition de football | Fort | Défi « bouge à chaque but », pronostics sans pari | Selon le parcours des Lions |
| 14 août | `mawlid` | Mawlid | Faible | Vœux | Non |
| 7 sept. | `back_to_school` | Rentrée | Fort | Programmes, offre étudiants et universités | Oui |
| 29 sept. | `world_heart_day` | Journée du cœur | Moyen | Vidéo exercice et post (🔴) | Non |
| octobre | `pink_october` | Octobre rose | Moyen | Story de sensibilisation, lien vers des structures de dépistage partenaires | Non |
| 16 oct. | `world_food_day` | Journée de l'alimentation | Fort | Série de 6 plats « Ce que contient ton plat » | Non |
| novembre | `movember` | Movember | Faible | Post santé des hommes | Non |
| 14 nov. | `world_diabetes_day` | Journée du diabète | Fort | Post et vidéo (🔴, mention santé, aucune promesse) | Non |
| 26 → 29 nov. | `black_friday` | Black Friday | Fort | Story promo, compte à rebours | Oui, la plus forte de l'année |
| 25 déc. | `christmas` | Noël | Fort | Vœux, recettes de fête, bilan de l'année | Offre de fin d'année |

## 2. Kits détaillés

Chaque kit suit le déroulé du § 8.4 du plan : J-30 production, J-14 partenaires, J-7 annonce, J-1 rappel, Jour J, J+1 à J+3 bilan, J+7 mesure.

### 2.1 Reprise de janvier (`new_year`)

| Moment | Canal | Français | English |
|---|---|---|---|
| J-7 (25 déc.) | Push | « En 2027, on commence en douceur ? Le défi des 21 jours arrive le 1er janvier. » | "Start 2027 gently? The 21-day challenge opens on 1 January." |
| Jour J | Push | « Bonne année {prénom} ! Ton défi commence aujourd'hui : un scan par jour, c'est tout. » | "Happy New Year {prénom}! Your challenge starts today: one scan a day, that's all." |
| Jour J | Story `story-moment` | headline « Nouvelle année, nouveaux réflexes » · body « 21 jours, un repas scanné par jour. » · cta « Je relève le défi » | headline "New year, new habits" |
| J+21 | Push | « 21 jours ! Ta carte du défi est prête à partager. » | "21 days! Your challenge card is ready to share." |
| Promo | Story `story-promo` | headline « {remise} sur Plus pour bien commencer » · jusqu'au 31 janvier | — |

### 2.2 Ramadan (`ramadan`)

- **Ton** : respectueux, sans promo agressive, sans image de nourriture pendant la journée de jeûne.
- **Rappels décalés** : les rappels de repas passent au suhoor et à l'iftar pendant tout le mois.

| Moment | Texte |
|---|---|
| J-1 | « Ramadan Mubarak, {prénom}. Omeo adapte tes rappels au suhoor et à l'iftar. » |
| Pendant (contenu, 3 fois par semaine) | « Un iftar qui hydrate : commence par de l'eau et un fruit, puis le plat. » · « Un suhoor qui tient : des féculents complets et des protéines. » · « Bouillie, beignets, jus : savoure, en gardant une portion raisonnable. » |
| Aïd el-Fitr | « Aïd Moubarak à toi et à tes proches ! » |
| Mention | Pour une personne diabétique ou sous traitement : « Parle à ton médecin avant de jeûner. » |

### 2.3 Tabaski (`tabaski`)

| Moment | Texte |
|---|---|
| J-7 | Recette « Mouton grillé et crudités » dans « Recette en 30 s » |
| Jour J | « Bonne fête de Tabaski, {prénom} ! Profite de ce moment en famille. » |
| J+1 | « Après la fête, une journée plus légère : légumes, eau, une marche. Pas de culpabilité. » |

### 2.4 Fête nationale (`cm_national_day`)

| Moment | Texte |
|---|---|
| J-7 | Série « Le Cameroun dans l'assiette » : un plat par région (ndolé du Littoral, eru du Sud-Ouest, koki de l'Ouest, kondre de l'Ouest, sauce jaune de l'Extrême-Nord, mbongo tchobi du Centre), une pièce par jour |
| Jour J | « Bonne fête nationale ! Aujourd'hui, on célèbre nos plats. » · story aux couleurs d'Omeo (on ne reproduit pas le drapeau ni les armoiries) |
| Défi | « 20 minutes de marche pour le 20 mai » |

### 2.5 CAN : « Bouge à chaque but »

- **Défi** : 10 squats ou 20 montées de genoux à chaque but des Lions.
- **Pronostics sans pari** : un pronostic par match dans l'app, gagné en badges, jamais en argent.
- Conseils grignotage : « Devant le match : arachides grillées en petite portion, fruits, eau. »
- **Interdits** : le logo de la CAF ou de la Fédération, et le nom d'un joueur sans accord. Si l'équipe est éliminée, pas de moquerie, et on passe au message « On reste en forme pour la prochaine ».

### 2.6 Rentrée (`back_to_school`)

| Cible | Texte |
|---|---|
| Étudiants | « Rentrée : mange mieux avec un petit budget. Recettes à moins de {prix} FCFA dans Omeo. » (prix tirés des recettes, jamais inventés) |
| Parents | « Le goûter de la rentrée : 5 idées simples et locales. » |
| Universités partenaires | Affiche `poster-partner-qr` avec le code de l'université |

### 2.7 Black Friday (`black_friday`)

| Moment | Texte |
|---|---|
| J-3 | « Notre plus belle offre de l'année arrive vendredi. » |
| Jour J | Story `story-promo` : « {remise} sur Omeo Plus, jusqu'au {date_fin}. » |
| Dernier jour | « Dernières heures pour {remise} sur Plus. » |

Règles : un vrai prix barré, celui de l'offre réglée dans l'admin, jamais de faux compte à rebours ni de fausse rareté.

### 2.8 Journées de la santé (diabète, cœur, hypertension, obésité, cancer)

Elles passent toutes chez l'opérateur (🔴) et portent la mention santé. Le format est toujours le même : une habitude simple, un plat local adapté, et « parle à un professionnel de santé ».

| Journée | Message |
|---|---|
| Diabète | « Connaître ce que contient ton assiette, c'est un premier pas. Fais-toi dépister : c'est simple et rapide. » |
| Cœur | « 30 minutes de marche par jour, c'est un cadeau pour ton cœur. » |
| Hypertension | « Le cube et le sel, on peut les réduire peu à peu : les épices locales donnent aussi du goût. » |
| Obésité | « Chaque corps est différent. On avance à son rythme, sans jugement. » |

### 2.9 Noël et bilan de l'année (`christmas`)

- **Jour J** : « Joyeux Noël, {prénom} ! » et une recette de fête plus légère.
- **27 au 31 déc.** : le bilan de l'année dans l'app (« Ton année avec Omeo »), en carte à partager. Il ne montre que des chiffres personnels, et seulement à l'usager lui-même.

## 3. Crises

En cas de deuil national, de catastrophe ou de crise, le moteur suspend toutes les campagnes du pays et l'opérateur décide de la reprise (🔴). Aucun message d'opportunité.

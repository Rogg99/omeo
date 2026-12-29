# Publicité et fiche store

## 1. Publicité payante (P2 seulement)

> La publicité ne démarre qu'en P2, après les critères de sortie de P1 (rétention J30 ≥ 20 %, note ≥ 4,3, scan réussi ≥ 85 %). Plafond mensuel : `marketing.ads_monthly_cap_cents`. Les segments n'acceptent que `locales`, `goals`, `age_min`, `age_max` et `sex`, sans liste d'emails ni de numéros.

### Trois angles, deux variantes A/B chacun

| Angle | Variante | Texte principal (125 caractères au plus) | Titre (40 caractères au plus) | Visuel |
|---|---|---|---|---|
| **Nos plats** | A | Les applis de nutrition ne connaissent pas le ndolé. Omeo, si. Une photo et tu sais ce que tu manges. | L'appli qui connaît tes plats | Vidéo « Ce que contient ton plat », épisode 1 |
| | B | Eru, koki, poulet DG : Omeo reconnaît nos plats en une photo. | Pensée pour nos plats | Carrousel de 4 plats |
| **Sans saisie** | A | Fini de tout taper. Prends ton assiette en photo, Omeo fait le reste. | Une photo, c'est tout | Vidéo de lancement, de 3 à 13 s |
| | B | Suivre ce que tu manges en 5 secondes par repas. | 5 secondes par repas | Capture de l'écran de scan |
| **Coach bienveillant** | A | Mieux manger sans te priver ni culpabiliser. Omeo t'accompagne à ton rythme. | Un coach, sans jugement | Story brun et crème |
| | B | Des conseils simples pour tes plats de tous les jours. | Des petits pas qui comptent | Vidéo « Recette en 30 s » |

**Appel à l'action** : « Installer » (objectif installation) · **Destination** : lien suivi `/l/{slug}` par variante.

### Audiences de départ (Cameroun)

| Segment | `locales` | `goals` | Âge |
|---|---|---|---|
| Équilibre, francophones | `fr` | équilibre, prévention | 22-45 |
| Équilibre, anglophones (Nord-Ouest, Sud-Ouest) | `en` | équilibre, prévention | 22-45 |
| Sport | `fr`, `en` | masse, perte de poids | 18-35 |

Ciblage géographique : Douala et Yaoundé d'abord, puis Bafoussam, Bamenda et Buea. Pas de ciblage par état de santé.

### Règles de pilotage
- Un angle sous 0,2 % de clics après 1 000 vues est coupé automatiquement.
- Pause automatique si le coût d'un abonné dépasse 40 % de `marketing.subscriber_value_cents`.
- Les créations sont renouvelées toutes les 3 semaines pour éviter la lassitude.

## 2. Fiche Google Play

**Titre** (30 caractères au plus) : `Omeo : nutrition et plats locaux`
*EN : `Omeo: nutrition & local food`*

**Description courte** (80 caractères au plus) :
FR : `Scanne ton plat en photo et découvre ce que tu manges. Pensée pour nos plats.`
EN : `Snap your plate and see what you really eat. Built for African dishes.`

**Description longue (FR)** :

> **Scanne. Comprends. Mange mieux.**
>
> Omeo est l'appli de nutrition qui connaît enfin nos plats. Ndolé, eru, koki, poulet DG, sauce jaune, poisson braisé : prends ton assiette en photo, et Omeo te dit ce qu'elle contient.
>
> **Ce que tu peux faire avec Omeo**
> • Reconnaître ton plat en une photo, sans rien taper
> • Voir les calories, protéines, glucides et lipides de chaque repas
> • Suivre ta journée et ta semaine en un coup d'œil
> • Trouver des recettes locales plus légères
> • Bouger avec des exercices simples, sans matériel
> • Avancer à ton rythme, avec un coach qui ne juge pas
>
> **Pensée ici, pour nos plats**
> Les autres applis connaissent mal la cuisine africaine et demandent de tout saisir à la main. Omeo a été construite autour de nos plats, et apprend de nouvelles recettes chaque mois.
>
> **Omeo Plus**
> Va plus loin avec des scans illimités, des programmes complets et des bilans détaillés. Essai gratuit selon l'offre en cours.
>
> Omeo ne remplace pas l'avis d'un médecin ou d'un diététicien. Les valeurs sont des estimations pour une portion moyenne.

**Description longue (EN)** : même structure, à partir des textes anglais de [01-charte.md](01-charte.md).

**Mots-clés à faire apparaître naturellement** : nutrition, calories, plats africains, cuisine camerounaise, régime équilibré, perte de poids, suivi des repas, recettes, coach, santé.

**Catégorie** : Santé et remise en forme · **Classification** : tout public.

## 3. App Store (P2, iOS)

- **Sous-titre** (30 caractères au plus) : `Tes plats, en une photo`
- **Texte promotionnel** (170 caractères au plus, modifiable sans nouvelle version) : `Nouveau : {nouveauté}. Scanne ton plat et découvre ce que tu manges vraiment.`
- **Mots-clés** (100 caractères au plus) : `nutrition,calories,afrique,cameroun,ndole,recette,regime,repas,coach,sante,poids`
- Aucun prix, aucun lien de paiement externe.

## 4. Réponses types aux avis

| Avis | Réponse |
|---|---|
| Positif | « Merci {prénom} ! Ça nous fait vraiment plaisir. Si un plat te manque, dis-le-nous dans l'appli (Profil, puis Aide). » |
| Plat mal reconnu | « Merci du signalement. Tu peux corriger le plat depuis la fiche du scan : ta correction nous aide à améliorer la reconnaissance. » |
| Paiement ou remboursement | « Désolés pour ce souci. Écris-nous depuis Profil, puis Aide, pour qu'on regarde ton compte, sans partager tes informations ici. » |
| Bug | « Merci, on regarde. Peux-tu nous dire ton modèle de téléphone depuis Profil, puis Aide ? » |

Jamais de réponse qui promet un remboursement hors des règles de l'admin, ni de détail sur le compte d'un usager en public.

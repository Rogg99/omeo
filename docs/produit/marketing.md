# Marketing et moteur marketing automatisé

> Plan marketing d'Omeo et conception du **moteur marketing** : production des vidéos, affiches, promos et annonces, recherche de partenaires, rapprochement client. Le moteur suit les règles de l'[exploitation autonome](../technique/exploitation-autonome.md) : un seul humain, l'opérateur, ne tranche que les décisions critiques.
>
> Contenus prêts à produire (Cameroun) : [docs/marketing](../marketing/README.md).
>
> Statut (2026-12-29) : lots M1 à M9 livrés de bout en bout (API, contrat 1.17.0, site, admin, app, worker de rendu). Restent la création des comptes de marque et le branchement de l'outil de publication. Détail technique : [moteur-marketing.md](../technique/moteur-marketing.md).

## 1. Positionnement

- **Promesse** : « Scanne. Comprends. Mange mieux. » Tu photographies ton assiette de ndolé, de thiéboudienne ou d'attiéké, et Omeo te dit ce que tu manges vraiment.
- **Différence** : les plats africains d'abord. Les applis concurrentes connaissent mal ces plats et demandent une saisie manuelle qu'on évite.
- **Cible de départ** : adultes urbains d'Afrique francophone (Cameroun, Sénégal, Côte d'Ivoire, Togo), avec un smartphone Android dans la grande majorité des cas, souvent sur WhatsApp, TikTok et Facebook.
- **Ton** : chaleureux, local, concret, jamais culpabilisant. Coach bienveillant, pas médecin.

## 2. Garde-fous, valables pour tout contenu, humain ou automatique

1. **Aucune promesse médicale.** Pas de « guérit », « fait baisser la tension », « soigne le diabète », ni de chiffres de perte de poids garantis. Prévention et habitudes seulement, avec la mention de prudence quand le sujet touche une maladie.
2. **Rien d'inventé.** Pas de faux avis, de faux témoignages, de fausses statistiques ni de faux compteurs d'utilisateurs. Un témoignage n'est utilisé qu'avec l'accord écrit de son auteur, enregistré.
3. **Pas d'usurpation.** Aucun logo, nom ou visage d'une marque, d'un média ou d'une personne réelle sans accord écrit.
4. **Données personnelles.** Aucune donnée de santé ni de repas d'un usager dans une publicité. Le ciblage se fait par segments agrégés, jamais en exportant des emails ou des numéros vers une régie publicitaire sans consentement marketing explicite.
5. **Consentement marketing séparé** des consentements de service, révocable en un geste, respecté par tous les canaux (push, email, WhatsApp).
6. **Règles des stores.** Pas de lien de paiement externe dans l'app là où c'est interdit ([08](features/08-abonnement-paiement.md)). Les promos dans l'app passent par les offres des stores ou par les codes promo existants.
7. **Pression limitée.** Plafonds de sollicitation par usager (§ 5.3), heures calmes, et arrêt immédiat des messages marketing pendant une demande de support ouverte.
8. **Aucun prix ni remboursement promis hors des offres réglées dans l'admin.** Une promo qui fait sortir de l'argent au-delà du plafond est 🔴.

## 3. Phases, alignées sur l'évolution de l'app

On ne passe à la phase suivante que quand le **critère de sortie** est atteint. Le marketing n'accélère jamais avant que le produit retienne : faire venir des gens dans une app qui ne les garde pas brûle le budget et la réputation.

| Phase | État de l'app | Objectif marketing | Canaux principaux | Critère de sortie |
|---|---|---|---|---|
| **P0 Pré-lancement** | Mise en prod en cours, Omeo Annot actif | Liste d'attente, premiers testeurs, base de plats annotés | Site (liste d'attente), WhatsApp, cercle proche, annotateurs | 500 inscrits sur la liste, 50 testeurs actifs |
| **P1 Lancement pilote** | Android, un pays (Cameroun) | Prouver la rétention | Parrainage, WhatsApp, TikTok organique, 2 ou 3 micro-créateurs locaux | Rétention J30 ≥ 20 %, note store ≥ 4,3, scan réussi ≥ 85 % |
| **P2 Croissance locale** | Android + iOS, santé connectée (A-01 levé) | Acquisition rentable dans le pays pilote | Publicité payante (Meta, TikTok), partenariats salles et nutritionnistes, blog SEO | Coût d'acquisition < 40 % de la valeur d'un abonné sur 12 mois |
| **P3 Afrique francophone** | Plats du Sénégal, de Côte d'Ivoire, du Togo bien reconnus | Ouvrir pays par pays | Même recette, adaptée à chaque pays ; partenaires entreprises | Chaque pays ouvert atteint les critères de P1 |
| **P4 International** | Cuisines du monde, 8 langues | Diaspora puis grand public | Diaspora (France, Belgique, Canada), App Store Optimization, SEO multilingue | — |

**Règle d'ouverture d'un pays** : un pays n'est promu que si le scan y atteint le seuil de qualité (taux d'avis validés, alimenté par Omeo Annot). Le moteur lit cette donnée dans `foodscan` et refuse de lancer une campagne d'acquisition dans un pays sous le seuil.

## 4. Accompagnement de l'utilisateur dans le temps

Le marketing ne s'arrête pas à l'installation. Chaque étape du cycle de vie a un objectif, un déclencheur calculé par l'API et un message. Les messages vivent dans l'app d'abord (push et centre de notifications), puis par email ; WhatsApp seulement avec un accord explicite.

| Moment | Déclencheur (API) | Objectif | Message type |
|---|---|---|---|
| **J0** inscription | compte créé | Premier scan dans les 10 minutes | « Photographie ton prochain repas, on s'occupe du reste » |
| **J0 + 4 h** sans scan | aucun repas | Débloquer | Vidéo de 15 s : un scan de bout en bout |
| **J1** | premier scan fait | Créer l'habitude | Résultat du jour, objectif d'hydratation |
| **J2** | fin d'essai demain | Montrer la valeur avant le choix | Bilan des 2 jours : repas, apports, série |
| **J3** fin d'essai | passage en Free | Conversion sans pression | Offre Plus, l'annuelle mise en avant ; Free reste utilisable |
| **J7** | 7 jours d'usage | Ancrer | Premier résumé de la semaine, premier badge |
| **J8** | progression bloquée à 7 jours (Free) | Conversion par la valeur | « Ta courbe sur 30 jours t'attend dans Plus » |
| **J14** | usage régulier | Activer le parrainage | « Invite 1 ami, gagne 7 jours de Plus » |
| **J30** | 1 mois | Fidéliser | Bilan du mois, programme ou challenge suggéré |
| **Quota épuisé** | quota Free atteint | Conversion au bon moment | Déjà prévu ([02](02-offres-quotas.md)) |
| **Inactif 5 jours** | aucun repas depuis 5 j | Réactiver | Recette locale de saison, défi facile |
| **Inactif 21 jours** | aucun repas depuis 21 j | Reconquérir | Nouveauté de l'app, ou essai Plus de 3 jours offert |
| **Résiliation** | abonnement résilié | Comprendre, retenir | Question courte sur le motif ; offre de pause si prévue |
| **Expiré + 30 j** | abonné perdu | Reconquête | Promo de retour, une fois par an au plus |
| **Anniversaire** | 1 an de compte | Gratitude | Bilan de l'année, partageable (sans données de santé détaillées) |
| **Avis store** | après un moment positif (badge, objectif tenu), jamais après une erreur | Note | Demande d'avis native du store |

**Score de risque de départ** : l'API calcule chaque jour un score par usager (fréquence de scan qui baisse, série cassée, quota jamais utilisé, erreurs de scan, support ouvert). Il oriente le choix du message, jamais une sanction.

### 4.1 Marquer les esprits : des mécanismes simples

On cherche peu de mécanismes, mais des moments dont l'usager se souvient et qu'il a envie de raconter. Chacun est calculé par l'API à partir de données qui existent déjà.

| Mécanisme | Ce que vit l'usager | Pourquoi ça marque |
|---|---|---|
| **Le premier « waouh »** | Au premier scan, Omeo reconnaît son plat local par son nom (« Ndolé aux crevettes, environ 650 kcal ») | La preuve immédiate que l'app est faite pour lui |
| **« Ton repas a été vérifié »** | Une analyse douteuse revient corrigée par un humain ([11](features/11-app-annotation.md)) | On s'est occupé de lui personnellement |
| **La série et son bouclier** | Une série de jours suivis ; 1 bouclier par semaine (2 en Plus) sauve un jour oublié | La peur de perdre sa série fait revenir, et le bouclier évite la frustration qui fait abandonner |
| **Le compteur de victoires** | « Ce mois-ci : 12 jours dans ton objectif, 4,2 L d'eau de plus que le mois dernier » | Des progrès concrets, même quand le poids stagne |
| **La carte de la semaine** | Chaque dimanche, une belle carte (plat le plus mangé, meilleure journée, série) à partager sur WhatsApp, sans données de santé détaillées | Fierté, et publicité gratuite par le partage |
| **Le bilan de l'année** | En décembre, un récit animé de l'année : repas, plats préférés, kilomètres, badges | Moment fort, très partagé |
| **Les surprises** | Sans prévenir, après un vrai effort : un badge rare, 3 jours de Plus offerts, une recette débloquée | La surprise marque plus qu'une récompense attendue. Au plus 1 par mois et par usager |
| **Les fêtes locales** | Thème et défis de Ramadan, Tabaski, Noël, CAN, avec un badge à durée limitée | L'app vit au rythme de sa culture |
| **Le prénom et la langue** | Messages au prénom, dans sa langue, avec les plats de son pays | On se sent connu, pas ciblé |
| **Le palier d'ancienneté** | 3 mois, 6 mois, 1 an d'abonnement : badge, message de remerciement, avantage (accès anticipé, mois offert à 1 an) | L'ancienneté a une valeur qu'on n'a pas envie de perdre |

### 4.2 Garder l'abonné : résiliation et remboursement

Principe : **on propose mieux, on ne bloque jamais.** Résilier reste possible en quelques gestes partout, et un remboursement demandé reste traité par l'opérateur (règle 7 de l'[exploitation autonome](../technique/exploitation-autonome.md)). Les offres de rétention viennent avant la décision, pas à la place du droit.

#### Prévenir, avant toute envie de partir

- **Score de risque élevé chez un abonné** : le moteur réagit avant la résiliation par un rappel de la valeur (« Ce mois-ci, Plus t'a servi 46 analyses »), une aide (tutoriel, programme adapté), ou une surprise (§ 4.1).
- **Rappel avant le renouvellement annuel**, 7 jours avant, avec le bilan de l'année. Un renouvellement attendu ne surprend pas, et une surprise sur la carte bancaire est la première cause de demande de remboursement.
- **Paiement en échec** : période de grâce, puis messages simples pour mettre à jour le moyen de paiement. Beaucoup de « départs » sont seulement des cartes expirées.

#### Au moment de la résiliation : le parcours « avant de partir »

Sur le site, on contrôle le parcours. Dans les stores, on ne peut pas intercepter la résiliation, mais on la connaît par les notifications serveur de Google et d'Apple (« ne se renouvellera pas »), et on peut utiliser leurs offres natives : offres promotionnelles et offres de reconquête chez Apple, pause et offres de retour chez Google.

1. **Une question, un geste** : « Pourquoi pars-tu ? » Trop cher / je ne l'utilise pas assez / le scan se trompe / j'ai atteint mon objectif / autre.
2. **Une offre adaptée au motif**, une seule, avec le bouton « Résilier quand même » toujours visible :

| Motif | Offre proposée |
|---|---|
| Trop cher | −50 % pendant 3 mois, ou passage du mensuel à l'annuel au prix réduit |
| Je ne l'utilise pas assez | **Pause** de 1 à 3 mois, sans perdre la série ni les données |
| Le scan se trompe | Ticket prioritaire, plats corrigés en priorité par Omeo Annot, 1 mois offert |
| Objectif atteint | Passage à un programme « maintien », ou pause |
| Autre | Aucune offre, merci et au revoir |

3. **Une confirmation honnête** : la date jusqu'à laquelle Plus reste actif, et ce qui est gardé (données, badges, série).

#### Devant une demande de remboursement

- Le Gestionnaire prépare le dossier pour l'opérateur, avec une **alternative à proposer**, que l'usager est libre de refuser : mois offerts, réduction sur la période suivante, ou passage à une offre moins chère.
- L'alternative n'est jamais présentée comme une condition, et la demande de remboursement suit son cours tant que l'usager ne l'a pas retirée lui-même.
- Dans les stores, le remboursement est décidé par Google ou Apple. On ne peut qu'informer l'usager, et réagir après coup par une offre de retour.

#### Après le départ : reconquête

- À J+7 : rien. Respecter la décision.
- À J+30 : une offre de retour (1er mois à −50 % ou 1 mois offert sur l'annuel), avec ce qui a changé depuis.
- À J+90 : une nouveauté majeure seulement, s'il y en a une. Puis silence.
- **Une offre de rétention par abonné et par an au plus**, sinon tout le monde apprend à résilier pour obtenir la réduction.

#### Promotions spéciales

| Promotion | Pour qui | Quand |
|---|---|---|
| **Prix fondateur** | Les 1 000 premiers abonnés du pays pilote | Prix bloqué à vie tant que l'abonnement reste actif ; un argument fort pour ne pas résilier |
| **Prix fidélité** | Abonnés depuis 1 an | Renouvellement annuel à −20 % |
| **Offre de fête** | Tous | Ramadan, Tabaski, Black Friday, anniversaire d'Omeo, 1 semaine au plus |
| **Offre duo** | Un abonné et un proche | 2 abonnements annuels au prix réduit (si les stores le permettent, sinon sur le site) |
| **Offre partenaire** | Salariés, membres d'une salle | Code dédié, à vie ou sur 12 mois |
| **Offre de retour** | Anciens abonnés | Voir la reconquête, ci-dessus |

Règles communes : chaque offre est réglée dans l'admin (montant, durée, plafond d'utilisation, budget), a une date de fin, et son coût est suivi. Une offre qui fait passer le prix sous le seuil réglé dans l'admin, ou qui dépasse son budget, est 🔴.

## 5. Le moteur marketing

### 5.1 Circuit

```
 Événements (inscription, scan, quota, abonnement, inactivité, nouveauté)
 Calendrier (saisons, fêtes, sport)          Données agrégées (pays, segments)
                │                                       │
                ▼                                       ▼
        1. Planificateur ─── table de politique marketing (§ 6)
                │
                ▼
        2. Studio : génère la pièce (vidéo, affiche, texte, promo)
           à partir des modèles de marque et des contenus de l'app
                │
                ▼
        3. Contrôle : garde-fous du § 2 (règles + relecture par le Gestionnaire),
           plafonds, consentement, langue, RTL
                │
        🟢/🟡/🟠 ──► 4. Diffusion (push, email, réseaux, store, blog)
        🔴      ──► Opérateur (dossier + aperçu + recommandation)
                │
                ▼
        5. Mesure (UTM, deep links, codes) ──► 6. Apprentissage : on garde ce qui marche
```

Le moteur est une app Django `apps/marketing`, avec des tâches Celery beat, comme le blog. Il réutilise : `AdminAlert`, `ApprovalService`, le Gestionnaire, les campagnes de notifications, les codes promo, les codes d'invitation, la clé OpenRouter et le bot Telegram.

### 5.2 Les modules

#### Vidéos
- **Sources** : contenus déjà dans l'app (recettes, plats, exercices, plantes, conseils) et captures réelles de l'app.
- **Formats** : 9:16 de 15 à 30 s (TikTok, Reels, Statuts WhatsApp), 16:9 pour YouTube et la fiche store.
- **Fabrication** : modèles animés versionnés (HTML et CSS rendus en vidéo, ou Remotion), voix de synthèse par langue, sous-titres incrustés obligatoires (la plupart des vidéos se regardent sans le son), musique libre de droits.
- **Séries récurrentes** : « Ce que contient vraiment ton plat » (un plat local, ses apports), « Recette en 30 s », « Exercice du jour », « Vrai ou faux », « Nouveau dans Omeo ».
- **Jamais** de visage généré présenté comme un vrai usager, ni de résultats corporels « avant / après ».

#### Affiches et visuels
- Modèles SVG ou HTML aux couleurs du [design system](../technique/design-tokens.md), rendus en PNG et PDF : carré, story, bannière, affiche A3 imprimable (salles de sport, pharmacies, entreprises partenaires), avec un QR code vers un lien suivi.
- Déclinés automatiquement dans les 8 langues, arabe en RTL, textes tirés de `shared/i18n`.
- Un contrôle automatique vérifie le contraste, la lisibilité et la taille du texte avant toute diffusion.

#### Promos
- Calendrier : janvier (reprise), Ramadan, Tabaski, fête du travail, été et chaleur, rentrée, Black Friday, grands événements sportifs (CAN), anniversaire d'Omeo.
- Mécanismes existants : codes promo, essai prolongé, parrainage. Offres d'introduction des stores pour l'achat dans l'app.
- Chaque promo a une date de fin, un plafond d'utilisation et un coût estimé. Le moteur arrête une promo qui dépasse son budget.

#### Annonces
- À chaque version : le moteur lit les notes de version et en tire la note du store, le message « Nouveau dans Omeo » dans l'app, une vidéo courte et un post. Un pays qui reçoit une nouvelle cuisine reconnue a sa propre annonce.
- Les annonces ne parlent que de ce qui est livré et activé pour l'usager qui les reçoit.

#### Recherche de partenaires
- **Cibles** : salles de sport et coachs, nutritionnistes et diététiciens, cliniques de prévention, pharmacies, entreprises (bien-être des salariés), mutuelles et assureurs, écoles et universités, restaurants « healthy », créateurs de contenu cuisine et sport, ONG de santé publique.
- **Pipeline** : repérage (sources publiques, annuaires, Google Maps) → fiche partenaire avec score d'adéquation → premier message personnalisé rédigé par le Gestionnaire → relances → rendez-vous → accord.
- **Offres partenaires** : code promo dédié avec suivi, affiche imprimable avec QR, tableau de bord des inscrits apportés (chiffres agrégés seulement), commission ou mois offerts.
- Ne collecter que des coordonnées professionnelles publiques, respecter les désinscriptions, et ne jamais écrire en se faisant passer pour une personne réelle.

#### Rapprochement client
- **Segments** calculés par l'API : pays, langue, objectif (perte de poids, masse, équilibre, prévention), offre, ancienneté, usage, score de risque.
- **Écoute** : question de satisfaction courte à J30 puis tous les 3 mois, analyse des avis store et des demandes de support (thèmes, irritants), remontée des plats mal reconnus vers Omeo Annot.
- **Ambassadeurs** : les usagers fidèles qui parrainent beaucoup reçoivent des avantages (jours de Plus, accès anticipé aux nouveautés), sans réseau social dans l'app.
- **Boucle produit** : chaque mois, le moteur produit un rapport « ce que disent les usagers » pour l'opérateur. Le marketing nourrit la feuille de route, et pas seulement l'inverse.

### 5.3 Plafonds de sollicitation, par usager

| Canal | Plafond |
|---|---|
| Push marketing | 3 par semaine, jamais entre 21 h et 8 h, heure locale |
| Email marketing | 1 par semaine |
| WhatsApp | 2 par mois, seulement avec accord explicite |
| Promo | 1 active à la fois |
| Reconquête | 3 tentatives au plus, puis silence |

Les messages de service (sécurité, paiement, support) ne comptent pas dans ces plafonds.

## 6. Qui décide : table de politique marketing

| Action | Niveau | Décideur |
|---|---|---|
| Message du cycle de vie à partir d'un modèle validé | 🟢 | Règle |
| Visuel ou vidéo d'une série validée, sur un contenu déjà publié | 🟢 | Règle, après contrôle automatique |
| Post réseau programmé à partir d'une pièce validée | 🟢 | Règle |
| Baisse de performance d'une campagne, plafond approché | 🟡 | Règle (pause ou rotation) |
| Nouveau texte ou nouveau visuel hors modèle | 🟠 | Gestionnaire, après contrôle des garde-fous |
| Premier contact et relances d'un prospect partenaire | 🟠 | Gestionnaire, dans un plafond de 20 envois par jour |
| Promo dans les limites réglées dans l'admin | 🟠 | Gestionnaire |
| Offre de rétention ou de retour du § 4.2, dans les limites de l'admin et une fois par an | 🟢 | Règle |
| Surprise du § 4.1 (jours de Plus offerts), dans le plafond mensuel | 🟢 | Règle |
| Alternative proposée à une demande de remboursement | 🔴 | Opérateur, sur dossier du Gestionnaire |
| Nouveau modèle ou nouvelle série | 🔴 | Opérateur (une fois, puis 🟢) |
| Dépense publicitaire au-delà du plafond, ouverture d'un pays | 🔴 | Opérateur |
| Contrat, commission, accord de partenariat | 🔴 | Opérateur |
| Témoignage, contenu qui touche une maladie, réponse publique à une crise | 🔴 | Opérateur |

Un contenu refusé par le contrôle des garde-fous deux fois de suite passe en 🔴.

## 7. Mesure

- **Entonnoir** : visite → installation → inscription → premier scan → J7 actif → abonné → abonné renouvelé → parrain.
- **Indicateurs clés** : rétention J1, J7, J30 ; taux de conversion vers Plus ; coût d'acquisition par canal ; valeur d'un abonné sur 12 mois ; part des inscriptions par parrainage ; note store ; taux de désinscription par canal.
- **Attribution** : liens suivis (UTM) et liens profonds, code d'invitation, code promo partenaire, référent du store. Pas de pisteur tiers dans l'app sans consentement.
- **Tests** : chaque campagne a deux variantes au moins ; le moteur garde la meilleure et la retire quand elle s'use.
- **Tableau de bord** dans l'admin, et un résumé hebdomadaire sur Telegram.

## 8. Communications des dates importantes

Le calendrier est une donnée de l'admin, **par pays** : une date nationale du Sénégal ne part pas au Cameroun. Le moteur prépare chaque temps fort à l'avance et le déroule tout seul, selon le modèle du § 8.4.

### 8.1 Fêtes religieuses et culturelles

Les dates lunaires bougent chaque année et dépendent de l'observation de la lune : le moteur les reçoit d'une source de calendrier, l'admin peut les corriger, et les messages s'adaptent à la date annoncée dans chaque pays. Dates 2027 indicatives.

| Temps fort | Date 2027 (indicative) | Communication |
|---|---|---|
| **Ramadan** | ~8 février au ~9 mars | Thème spécial ; rappels décalés (suhoor avant l'aube, iftar au coucher du soleil) ; hydratation de nuit ; recettes de rupture équilibrées ; défi « 30 iftars équilibrés » ; jamais de rappel de repas pendant le jeûne |
| **Aïd el-Fitr (Korité)** | ~9-10 mars | Message de vœux ; repas de fête sans culpabiliser ; badge de la fête |
| **Carême et Pâques** | 10 février au 28 mars | Repas maigres équilibrés ; vœux de Pâques |
| **Tabaski (Aïd el-Kébir)** | ~16-17 mai | Vœux ; la viande de fête en portions raisonnables ; marche digestive après le repas |
| **Mawlid (Maouloud)** | ~14 août | Vœux, dans les pays qui la célèbrent |
| **Magal de Touba** | selon le calendrier (Sénégal) | Vœux, hydratation pour les pèlerins |
| **Noël et Nouvel An** | 25 décembre, 1er janvier | Vœux ; repas de fête ; bilan de l'année (§ 4.1) ; « nouvelle année, nouvelle série » |
| **Saint-Valentin** | 14 février | Offre duo ; « prends soin de toi et de l'autre » |
| **Fête des mères et des pères** | selon le pays | Offrir un abonnement Plus (carte cadeau sur le site) |

### 8.2 Journées mondiales de la santé

Le cœur de la crédibilité d'Omeo : chaque journée donne un article du blog, une vidéo, une affiche, un défi dans l'app et un argument pour approcher un partenaire santé (§ 5.2). Toujours en prévention, jamais en diagnostic (§ 2).

| Date | Journée | Angle Omeo |
|---|---|---|
| 4 février | Journée mondiale contre le cancer | Alimentation et prévention |
| 4 mars | Journée mondiale de l'obésité | Le poids sans honte ; petits changements durables |
| 8 mars | Journée internationale des femmes | Nutrition des femmes : fer, grossesse, ménopause |
| 22 mars | Journée mondiale de l'eau | Défi hydratation de 7 jours |
| 6 avril | Journée internationale du sport | Défi de pas national |
| 7 avril | Journée mondiale de la santé | Bilan de santé, prévention |
| 17 mai | Journée mondiale de l'hypertension | Le sel caché dans nos plats ; recettes moins salées |
| 5 juin | Journée mondiale de l'environnement | Manger local et de saison |
| 29 septembre | Journée mondiale du cœur | Cardio, zone 2, défi marche |
| Octobre | Octobre rose | Prévention du cancer du sein, partenariats santé |
| 16 octobre | Journée mondiale de l'alimentation | Nos plats traditionnels, leurs vraies valeurs |
| Novembre | Movember | Santé des hommes |
| 14 novembre | Journée mondiale du diabète | Glycémie et repas ; défi « assiette équilibrée » ; temps fort annuel |

### 8.3 Dates nationales, sport et saisons

| Pays ou thème | Dates | Communication |
|---|---|---|
| **Cameroun** | 11 février (jeunesse), 20 mai (fête nationale) | Vœux ; défi de marche du défilé ; plats de fête |
| **Sénégal** | 4 avril (indépendance) | Vœux ; thiéboudienne revisité |
| **Côte d'Ivoire** | 7 août (indépendance) | Vœux ; attiéké et alloco sous la loupe |
| **Togo** | 27 avril (indépendance) | Vœux ; plats nationaux |
| **CAN et grandes compétitions** | selon le calendrier | Pronostics sans pari ; défi « bouge à chaque but » ; grignotage devant les matchs |
| **Marathons et courses locales** | selon le pays | Partenariat avec l'organisateur ; programme de préparation |
| **Rentrée** | septembre | Programmes ; offres étudiants, universités, entreprises |
| **Saison chaude et saison des pluies** | selon le pays | Hydratation, sport en intérieur, fruits de saison |
| **Black Friday, Cyber Monday** | fin novembre | La plus forte promo de l'année |
| **Anniversaire d'Omeo** | date de lancement | Remerciements, offre, chiffres réels de la communauté (agrégés) |

### 8.4 Déroulé d'un temps fort

| Moment | Ce que fait le moteur |
|---|---|
| **J-30** | Prépare les pièces (vidéo, affiches, textes dans les langues du pays), le défi et la promo éventuelle ; tout nouveau modèle part en 🔴 chez l'opérateur |
| **J-14** | Contacte les partenaires concernés (salles, nutritionnistes, entreprises) avec le kit du temps fort |
| **J-7** | Annonce dans l'app et sur les réseaux ; ouvre le défi aux inscriptions |
| **J-1** | Rappel court ; pour le Ramadan, active les rappels décalés |
| **Jour J** | Vœux personnalisés (prénom, langue), à une heure respectueuse ; badge du jour |
| **Pendant** | Défi suivi, contenus quotidiens, promo active avec date de fin |
| **J+1 à J+3** | Bilan personnel du défi ; carte à partager ; fin de la promo |
| **J+7** | Mesure : participation, conversions, désinscriptions ; on garde ce qui a marché pour l'an prochain |

Règles :
- Les vœux sont des messages de service courtois, mais ils comptent dans les plafonds du § 5.3. Un usager reçoit les fêtes de son pays et de sa langue, et peut couper les vœux religieux dans ses réglages.
- Pas plus de 2 temps forts actifs en même temps pour un usager. Si deux tombent ensemble, le moteur garde celui qui a le plus de poids dans le pays.
- Jamais d'humour ni de promo sur un deuil national, une catastrophe ou une crise : le moteur suspend toute campagne du pays et l'opérateur décide de la reprise (🔴).

## 9. Outils et budget

- **Interne d'abord** : génération par le moteur, rendu sur nos serveurs, IA par OpenRouter. Pas d'abonnement à une suite marketing tant que P1 n'est pas validée.
- **Externes nécessaires** : comptes de marque (TikTok, Instagram, Facebook, YouTube, WhatsApp Business), gestionnaire publicitaire Meta et TikTok à partir de P2, service d'envoi d'emails déjà en place.
- **Budget** : P0 et P1 à quasi zéro (organique, parrainage, micro-créateurs payés en mois de Plus ou petits forfaits). Publicité payante seulement en P2, avec un plafond mensuel réglé dans l'admin.

## 10. Lots de mise en œuvre

| Lot | Contenu | Phase visée |
|---|---|---|
| **M1** | Consentement marketing séparé, plafonds de sollicitation, liens suivis et attribution | P0 |
| **M2** | Cycle de vie : déclencheurs du § 4, score de risque, modèles de messages dans les 8 langues | P0-P1 |
| **M2 bis** | Moments qui marquent (§ 4.1) : bouclier de série, carte de la semaine, surprises, paliers d'ancienneté ; rétention (§ 4.2) : motif de départ, pause, offres par motif, prix fondateur, reconquête | P1 |
| **M3** | Studio visuels : modèles d'affiches et de posts, rendu PNG et PDF, QR codes, contrôle automatique | P1 |
| **M4** | Studio vidéo : modèles animés, voix, sous-titres, séries récurrentes | P1 |
| **M5** | Annonces de version ; calendrier des temps forts par pays (§ 8), dates lunaires, déroulé de J-30 à J+7, suspension en cas de crise | P1 |
| **M6** | Diffusion programmée vers les réseaux, publications à valider, mesure par pièce | P1-P2 |
| **M7** | Partenariats : fiches, score, rédaction et relances, codes et tableau de bord partenaire | P2 |
| **M8** | Rapprochement : questions de satisfaction, analyse des avis et du support, rapport mensuel, ambassadeurs | P2 |
| **M9** | Publicité payante : audiences par segment, plafonds, pause automatique | P2-P3 |

Chaque lot ajoute ses types d'événements à la table de politique du § 6 et ses lignes d'audit, comme les autres domaines de l'exploitation autonome.

## 11. Questions ouvertes

- Pays pilote : le Cameroun est proposé, à confirmer.
- Ouvre-t-on WhatsApp Business dès P1 (coût par message, modèles à faire valider par Meta) ?
- Rémunération des créateurs et des partenaires : mois de Plus, forfait ou commission ?
- Pause d'abonnement et offres de rétention : à reporter dans les règles de [08](features/08-abonnement-paiement.md).
- Montants des offres de rétention (−50 % pendant 3 mois, −20 % fidélité) et prix plancher : à confirmer.
- La pause d'abonnement est native chez Google Play ; sur l'App Store et sur le site, la remplace-t-on par des mois offerts ?
- Seuil de qualité du scan qui autorise l'ouverture d'un pays : à chiffrer avec `foodscan`.

# Moteur marketing (`apps/marketing`)

> Mise en œuvre du [plan marketing](../produit/marketing.md). L'API décide et envoie ; l'app, le site et l'admin affichent.
> Statut au 2026-12-29 : API livrée (lots M1 à M9), site (liens suivis, désinscription des partenaires). Contrat, admin et app : voir § 9.

## 1. Modules

| Module | Rôle | Lot |
|---|---|---|
| [rules.py](../../api/apps/marketing/rules.py) | Règles pures : plafonds, cycle de vie, score de risque, rétention, temps forts, partenaires, publicité, garde-fous, politique de décision | tous |
| [services.py](../../api/apps/marketing/services.py) | Envoi plafonné (`send`), attribution et liens suivis, passage quotidien, moments qui marquent, avant de partir, journal des décisions | M1, M2, M2 bis |
| [calendar.py](../../api/apps/marketing/calendar.py) | Temps forts par pays, déroulé de J-30 à J+7, suspension d'un pays, annonces de version | M5 |
| [studio.py](../../api/apps/marketing/studio.py) | Modèles de marque, visuels SVG, storyboard et sous-titres des vidéos, contrôle des pièces | M3, M4 |
| [diffusion.py](../../api/apps/marketing/diffusion.py) | Publications programmées, webhook signé, file manuelle, test A/B | M6 |
| [partners.py](../../api/apps/marketing/partners.py) | Fiches, score, rédaction par l'IA, envoi plafonné, relances, kit des temps forts, désinscription | M7 |
| [listening.py](../../api/apps/marketing/listening.py) | Satisfaction, rapport mensuel, ambassadeurs | M8 |
| [ads.py](../../api/apps/marketing/ads.py) | Campagnes payantes par segment agrégé, plafond mensuel, pause automatique | M9 |
| [decisions.py](../../api/apps/marketing/decisions.py) | Ce que déclenche une décision 🔴 approuvée par l'opérateur | tous |

## 2. Envoi : `services.send`

Tout message du moteur passe par `send`, idempotent par `dedupe_key` (table `Touch`). Contrôles, dans l'ordre :

1. **Consentement marketing** pour les messages promotionnels (parrainage, reconquête, temps forts). Les messages d'accompagnement (`GUIDANCE`) n'en ont pas besoin, mais l'usager peut les couper (`app_tips`).
2. **Pays suspendu** (`CountryFreeze`).
3. **Demande de support ouverte** : aucun message marketing pendant ce temps.
4. **Heures calmes marketing** : de 21 h à 8 h, heure locale.
5. **Plafond du canal** (`marketing.caps`, 3 notifications par semaine par défaut).

Les messages de service (`SERVICE` : paiement en échec, rappel de renouvellement, offre de rétention) ne passent par aucun de ces contrôles.

La notification part ensuite par `notifications.notify`, avec la catégorie `lifecycle` (accompagnement), `campaign` (promotion) ou `subscription` (service). Les textes par défaut sont dans [messages.py](../../api/apps/marketing/messages.py), en français et en anglais. Pour les remplacer ou les traduire, régler `marketing.messages.<code>`.

## 3. Passage quotidien

`tasks.lifecycle_tick` tourne toutes les heures et traite les usagers chez qui il est 10 h. Pour chacun :

1. Il calcule le **score de risque** et l'enregistre dans `Engagement`.
2. Il envoie **une seule étape du cycle de vie** au plus, dans l'ordre de priorité de `LIFECYCLE_ORDER`.
3. Si un abonné est à risque, il lance une **action préventive** : rappel de valeur, aide au scan ou mise à jour du paiement.
4. Il traite les **moments qui marquent** : palier d'ancienneté (un mois offert à 1 an), surprise (3 jours de Plus, une fois par mois après 14 jours actifs sur 21), carte de la semaine le dimanche.
5. Il envoie le **rappel 7 jours avant un renouvellement annuel**.
6. Il pose la **question de satisfaction** quand elle est due.

**Boucliers de série** : 1 par semaine en essai et en Free, 2 en Plus (réglage `gamification.streak_freezes_per_week`).

## 4. Rétention

- `POST /me/subscription/cancel-flow {reason}` renvoie une offre selon le motif, une fois par an, toujours avec `can_cancel: true` et le lien de gestion du store. La pause n'existe que sur Google Play ; ailleurs, elle devient 30 jours offerts. Une réduction est plafonnée par `marketing.max_retention_percent`.
- `POST /me/retention-offers/{id} {accept}` : accepter des jours offerts les ajoute (`grant_days`). Un code de réduction s'utilise ensuite au paiement.
- Une **résiliation faite dans un store** est détectée par `tasks.store_cancellations` (`auto_renew` passé à faux). L'usager reçoit l'offre une seule fois.
- Une **demande de remboursement** ouvre, avec `services.refund_alternative`, une décision 🔴. L'opérateur choisit s'il propose l'alternative. Elle n'est jamais une condition, et la demande de remboursement suit son cours.
- **Reconquête** : un code de retour (-50 %, 14 jours) à J+30, une nouveauté à J+90, trois tentatives au plus.

## 5. Temps forts

- `calendar.seed_year(année)` pose les dates fixes, les dates lunaires indicatives (`is_lunar`) et le Black Friday, sans rien écraser. La tâche `calendar_seed` le fait chaque 1er décembre pour l'année suivante. Une date corrigée dans l'admin n'est plus marquée lunaire.
- Pour l'année 2027, les dates lunaires sont posées : Ramadan, Korité, Pâques, Tabaski, Maouloud. Pour les années suivantes, ajouter les dates à `LUNAR`, ou les créer dans l'admin.
- `tasks.moments_advance` (chaque jour à 6 h 15) exécute chaque étape échue une seule fois (`steps_done`) :

| Étape | Action |
|---|---|
| `prepare` (J-30) | Pièces du studio |
| `partners` (J-14) | Kit envoyé aux partenaires |
| `announce` (J-7) | Annonce aux usagers |
| `eve` (J-1) | Rappel de la veille |
| `day` (jour J) | Message du jour |
| `recap` (lendemain de la fin) | Bilan |
| `measure` (J+7) | Mesure |

- Un usager a au plus 2 temps forts actifs : les plus lourds (`weight`) sont gardés. Les vœux religieux se coupent avec `religious_greetings`.
- **Crise** : `POST /admin/marketing/freezes` suspend tout envoi et toute publication du pays. Seul l'opérateur lève la suspension.

## 6. Studio et diffusion

- Les modèles de départ (`studio.DEFAULT_TEMPLATES`) sont créés non validés, avec une décision 🔴 chacun. Un modèle validé produit ensuite ses pièces sans intervention.
- Toute pièce passe le contrôle des garde-fous (`rules.check_texts`) : promesses médicales, longueur des textes, contraste WCAG AA. Un refus remet la pièce à revoir ; au deuxième refus, la décision revient à l'opérateur (🔴). Un sujet de santé (diabète, hypertension…) va lui aussi chez l'opérateur.
- Les **visuels** sont des SVG : texte échappé, arabe de droite à gauche, emplacement du QR code (`data-url`). Les **vidéos** sont des storyboards accompagnés de sous-titres SRT.
- **Worker de rendu** (`render.py`, tâche `render_assets` toutes les 10 minutes) : chaque pièce approuvée sans fichier est rendue avec la même mise en page que le SVG. Les posts, stories et bannières deviennent des PNG ; les affiches deviennent des PDF (A3, QR code réel vers le lien suivi). Les vidéos sont montées par ffmpeg (une image par scène avec son texte incrusté, H.264 9:16) ; les sous-titres SRT y sont joints en piste et une musique libre de droits peut s'ajouter par `render_music_key`. Le fichier va dans le stockage privé (`Asset.file_key`) et le webhook reçoit une URL signée valable 24 h (`asset.file_url`). Une publication dont le fichier n'est pas encore rendu attend (`error = awaiting_render`) ; `in_app` et `blog` n'ont pas besoin de fichier. L'image Docker embarque ffmpeg, DejaVu et libraqm (mise en forme de l'arabe). Sans ffmpeg, les vidéos attendent sans bloquer le reste.
- **Diffusion** : `marketing.publish_webhooks` associe chaque canal à l'URL de l'outil de publication (Make, Zapier, Buffer…). Cet outil détient les accès aux comptes de marque ; Omeo n'en stocke aucun. Le corps du webhook est signé (`X-Omeo-Signature`, HMAC-SHA256 avec `marketing.webhook_secret`). Sans webhook, la publication reste dans la file manuelle, comptée dans le résumé du lundi.
- Chaque publication a son lien suivi `/l/{slug}`. Une variante dont le taux de clic est sous 0,2 % après 1 000 vues voit ses publications programmées annulées (🟡).

## 7. Partenaires et publicité

- **Score des partenaires** (`rules.partner_score`) : type, audience, pays ouvert, joignable. Un pays est ouvert si son taux de scans réussis atteint le seuil : réglages `marketing.scan_success_rates` (par pays) et `marketing.country_open_threshold` (0,85).
- **Prise de contact** : le premier message est rédigé par l'IA, avec un modèle fixe en secours. Les envois partent du lundi au vendredi à 9 h 30, 20 par jour au plus (`marketing.partner_daily_cap`), avec deux relances à 5 et 10 jours, puis plus rien. Chaque email contient un lien de désinscription.
- **Accord** : passer un partenaire à `agreed` ouvre une décision 🔴. Une fois l'accord approuvé, le partenaire reçoit un code promo (`marketing.partner_free_days` jours offerts) et un lien suivi.
- **Publicité** : le segment n'accepte que `locales`, `goals`, `age_min`, `age_max` et `sex`. Une campagne dans un pays non ouvert, ou au-delà de `marketing.ads_monthly_cap_cents`, attend l'opérateur.
- **Pause automatique** : budget épuisé, plafond du jour dépassé, aucune installation, ou coût d'un abonné supérieur à 40 % de `marketing.subscriber_value_cents`.

## 8. Réglages (`marketing.*`)

| Clé | Défaut | Rôle |
|---|---|---|
| `caps` | `{"push": [3, 7], "email": [1, 7], "whatsapp": [2, 30]}` | Plafonds (nombre, jours) |
| `messages.<code>` | — | Textes des messages, par langue |
| `surprise_days` | 3 | Jours offerts par une surprise |
| `winback_percent` | 50 | Réduction du code de retour |
| `max_retention_percent` | 50 | Réduction maximale d'une offre de rétention |
| `store_url` | `{WEB_PUBLIC_URL}/download` | Destination des liens suivis |
| `publish_webhooks` | `{}` | URL de publication par canal |
| `webhook_secret` | `SECRET_KEY` | Signature des webhooks |
| `scan_success_rates` | `{}` | Taux de scans réussis par pays |
| `country_open_threshold` | 0,85 | Seuil d'ouverture d'un pays |
| `partner_daily_cap` | 20 | Envois aux partenaires par jour |
| `partner_free_days` | 14 | Jours offerts du code partenaire |
| `ads_monthly_cap_cents` | 0 | Plafond publicitaire mensuel (0 : tout passe par l'opérateur) |
| `subscriber_value_cents` | 0 | Valeur d'un abonné sur 12 mois |
| `render_font` | DejaVu | Chemin d'une police TTF pour le rendu (Nunito conseillée) |
| `render_music_key` | — | Clé d'une musique libre de droits dans le stockage privé, ajoutée aux vidéos |

## 9. État et reste à faire

**Fait** :

- **Contrat et clients** : contrat 1.17.0, clients TypeScript et Dart régénérés.
- **Site** : liens courts `/l/{slug}` et désinscription des partenaires.
- **Admin** : module Marketing avec la vue d'ensemble (décisions, moments, gels, partenaires), le studio, la diffusion (publication manuelle, annulation), la publicité (pause, reprise, fin), la rétention et l'écoute.
- **App mobile** : « Avant de partir », offre en cours (`omeo://subscription/offer`), carte de la semaine, bilan de l'année, sondage, préférences « Astuces » et « Fêtes religieuses », attribution par le référent Google Play au premier lancement après connexion.
- **Worker de rendu** : PNG, PDF et MP4 (§ 6).

**Reste à faire** :

- **Comptes de marque et outil de publication** : à créer par l'opérateur, puis renseigner `publish_webhooks` et `webhook_secret`.
- **Voix de synthèse** : non générée ; les vidéos sont sous-titrées, avec une musique facultative.
- **Image Docker** : la reconstruire (`docker compose build`) pour embarquer ffmpeg et les polices.
- **iOS** : attribution non lue (pas de référent équivalent côté App Store).

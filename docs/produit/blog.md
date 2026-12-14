# Blog Omeo et bot « Omeo Fit »

> Statut : les 7 étapes sont livrées (2026-12-13) : API, site, seeder, interactions, mobile, admin, bot, couvertures et IndexNow, Search Console. Reste à faire : voir « Ce qui reste » en fin de document. Un article par semaine, généré en brouillon par un bot interne, relu par un humain, publié avec un SEO entièrement automatisé.

## 1. Objectifs

- Faire venir des visiteurs depuis Google sur les sujets nutrition, cardio, sport, suivi santé et bien-être.
- Asseoir la crédibilité d'Omeo (E-E-A-T, les critères de crédibilité de Google pour les contenus santé) avec des articles sourcés.
- Renvoyer les lecteurs vers l'app (pages de fonctionnalités, téléchargement).

## 2. Rubriques (6 piliers)

Chaque pilier a sa page `/blog/<pilier>`. Elle sert de page centrale et renvoie vers tous ses articles, ce qui structure le maillage interne.

| Pilier | Exemples de sujets |
|---|---|
| **Nutrition** | Protéines : combien selon ton objectif ; jeûne intermittent, ce que dit la science ; décrypter une étiquette ; bien manger avec un petit budget |
| **Cardio & cœur** | Zone 2 : pourquoi tout le monde en parle ; VFC (variabilité cardiaque) expliquée simplement ; tension et mode de vie ; VO2max et longévité |
| **Sport & mouvement** | 10 000 pas, mythe ou repère utile ; renforcement après 40 ans ; récupération active ; programme débutant sur 4 semaines |
| **Suivi santé** | Lire ses données de montre ; le poids ne dit pas tout (tour de taille, composition) ; glycémie continue chez les non-diabétiques ; bilan sanguin annuel |
| **Bien-être & sommeil** | Sommeil et prise de poids ; stress et cortisol ; respiration ; écrans le soir |
| **Veille & recherche** | La recherche du mois ; tendances wearables ; nouvelles études GLP-1 ; démêler le vrai du faux sur les tendances santé des réseaux sociaux |

## 3. Rythme de publication

- **1 article par semaine, le mardi à 7 h** (heure de Paris).
- **Rotation sur 6 semaines** : Nutrition → Cardio → Sport → Suivi → Bien-être → Veille.
- **Ajustement selon la saison**, qui peut décaler la rotation :
  - janvier : reprise et résolutions ;
  - mai-juin : été, chaleur, hydratation ;
  - septembre : rentrée et routine ;
  - novembre-décembre : fêtes et excès.
- **Une fois par mois**, l'article Veille résume les études notables du mois.

### Exemple de trimestre

| Semaine | Pilier | Sujet |
|---|---|---|
| S1 | Nutrition | Bonnes résolutions alimentaires : ce qui tient vraiment |
| S2 | Cardio | Zone 2 : le cardio lent qui change tout |
| S3 | Sport | Reprendre le sport après les fêtes sans se blesser |
| S4 | Suivi santé | Ta montre dit que tu dors mal : que croire ? |
| S5 | Bien-être | Le Blue Monday existe-t-il ? Stress et lumière en hiver |
| S6 | Veille | Les études santé de janvier à retenir |
| S7 | Nutrition | Protéines : combien selon ton objectif |
| S8 | Cardio | VFC : l'indicateur de forme méconnu |
| S9 | Sport | Marche ou course : laquelle pour perdre du poids ? |
| S10 | Suivi santé | Tour de taille : le chiffre plus parlant que le poids |
| S11 | Bien-être | Sommeil et fringales : le lien prouvé |
| S12 | Veille | Les études santé de février et mars à retenir |

## 4. Le bot « Omeo Fit »

Il vit dans une app Django `apps/blog` et tourne avec 4 tâches Celery beat.

```
Lun 06:00  veille_scan     → récupère les sources, résume, attribue un score de pertinence
Lun 08:00  topic_pick      → choisit le sujet (pilier du jour + actualité + mots-clés)
Lun 09:00  draft_generate  → texte, citations, FAQ, image, métadonnées SEO
                             → statut "à relire" + notification dans l'admin
Mar 07:00  publish         → publie si l'article est validé, sinon reporte à la semaine suivante
```

**Aucun article n'est publié sans validation humaine.**

> Implémentation (étape 5) : `apps/blog/bot/` (`veille.py`, `topics.py`, `writer.py`) et `apps/blog/tasks.py`.
> - Réglages admin : `blog.bot_enabled`, `blog.veille_feeds` (liste `{url, publisher}`, https uniquement), `blog.pubmed_terms` (requête par rubrique), `ai.blog_model` (sinon `ai.text_model`). Clé : celle d'OpenRouter (Réglages > IA), donc un modèle Claude via OpenRouter.
> - Le brouillon est écrit en français puis traduit en anglais ; le JSON est refusé s'il cite une source absente, contient une formule interdite, un lien ou du HTML, n'a pas 4 à 6 questions de FAQ ou sort de 700 à 2 200 mots. Trois essais, sinon le sujet repasse en idée (rejeté au troisième échec). Chaque appel est journalisé (`GenerationLog` : modèle, jetons, coût).
> - L'article créé est « à relire », signé « Omeo Fit », daté du mardi suivant 07:00. Le mardi, `publish` ne fait que rafraîchir le site pour les articles déjà validés dans l'admin ; un brouillon non validé glisse d'une semaine.
> - Pas encore branchés : Google Trends et sociétés savantes (pas d'API ouverte fiable).
>
> Étape 6 (images, indexation) :
> - Couverture : photo Unsplash cherchée avec le mot-clé anglais du brouillon, copiée dans le bucket public (`blog/covers/`), crédit du photographe (`cover_credit`) affiché sous la couverture sur le site et dans l'app. Clé saisie dans Réglages > IA (`ai.unsplash_access_key`, chiffrée). Sans clé : aplat de la rubrique ; l'équipe peut choisir une autre image à la relecture. Image Open Graph : déjà générée par le site.
> - IndexNow : à la validation d'un article dans l'admin, un ping est programmé à l'heure de parution, avec l'adresse de chaque langue. Variables `INDEXNOW_KEY` (API et site, identiques ; le site sert la clé dans `/.well-known/indexnow.txt`) et `WEB_PUBLIC_URL` (API).
>
> Étape 7 (boucle de suivi, dimanche 05:00, `search_sync`) :
> - Variables `SEARCH_CONSOLE_PROPERTY` (par défaut `sc-domain:my-omeo.app`) et `SEARCH_CONSOLE_SERVICE_ACCOUNT_JSON` (compte de service ajouté en lecture à la propriété). Sans elles, la tâche ne fait rien.
> - Statistiques de chaque article sur 28 jours (`ArticleSearchStat`, toutes langues confondues).
> - Article publié depuis plus de 90 jours dont les clics baissent d'au moins 30 % (et au moins 20 clics avant) : suggestion de mise à jour (`Topic.refresh_of`), que le bot ne traite jamais.
> - Requêtes vues au moins 100 fois, classées au-delà de la 8e place, rattachables à une rubrique et pas encore couvertes : jusqu'à 5 idées de sujets par semaine, reprises par `topic_pick`.

### 4.1 Veille (`veille_scan`)

Uniquement des sources sérieuses et citables :

- PubMed (API E-utilities), filtré par mots-clés et par piliers ;
- flux RSS de l'Inserm, de l'OMS, de l'ANSES et de Santé publique France ;
- sociétés savantes : ESC (cardiologie), ACSM (médecine du sport) ;
- Google Trends, pour connaître les sujets que les gens recherchent.

Chaque source est enregistrée avec son URL ou son DOI, un résumé et un score de pertinence. La liste des sources se configure dans l'admin.

### 4.2 Choix du sujet (`topic_pick`)

Le sujet est choisi en combinant :

- le pilier prévu par la rotation (et la saison) ;
- les sources de la semaine qui ont le meilleur score ;
- le potentiel de recherche (Trends, puis Search Console une fois en place) ;
- l'absence de doublon : comparaison avec les mots-clés et sujets déjà publiés.

Le bot garde aussi une réserve d'idées (`Topic` au statut « idée »), que l'équipe peut compléter à la main.

### 4.3 Rédaction (`draft_generate`)

L'article est écrit par l'API Claude, avec des sorties structurées (JSON validé par un schéma) :

- 1 200 à 1 800 mots : chapô, sous-titres H2/H3, encadré « À retenir », FAQ de 4 à 6 questions ;
- 1 à 2 citations sourcées, tirées des sources collectées. **Aucune citation inventée** : une citation doit renvoyer à une source enregistrée ;
- une section « Sources » en fin d'article ;
- une version française et une version anglaise ;
- un avertissement médical automatique (« Cet article ne remplace pas un avis médical ») et la mention « Relu par … ».

Garde-fous :

- liste de formulations interdites (« guérit », « remplace votre traitement », promesses chiffrées de perte de poids…) ;
- refus des sujets hors de notre champ (diagnostic, médicaments sur ordonnance) ;
- nouvelle génération si la validation par le schéma ou les règles échoue.

### 4.4 Images

- **Couverture** : image générée par IA dans la charte Omeo (style fixé par prompt, palette de la marque), ou à défaut photo Unsplash avec crédit.
- **Image Open Graph** 1200×630 générée par `next/og` : titre, pilier, logo.
- **Texte alternatif** (`alt`) généré automatiquement et modifiable à la relecture.
- Formats AVIF/WebP, dimensions explicites.

### 4.5 Relecture dans l'admin

Écran « Blog » de l'admin Next :

- liste des brouillons avec statut et date de publication prévue ;
- aperçu fidèle FR/EN ;
- édition du texte, des métadonnées SEO et des images ;
- bouton « Régénérer la section » ;
- score SEO (longueur du titre et de la description, mot-clé, liens internes, texte alternatif) ;
- bouton « Valider » (renseigne `reviewed_by`) ou « Rejeter » (avec un motif, gardé pour améliorer les prompts).

## 5. SEO automatisé

| Élément | Automatisation |
|---|---|
| URL | `/blog/<pilier>/<slug>` (et `/en/blog/...`), slug court construit sur le mot-clé principal |
| Métadonnées | Balise `title` de 60 caractères max, `meta description` de 155 max, contrôlées par des règles |
| Données structurées (JSON-LD) | `BlogPosting`, `FAQPage`, `BreadcrumbList`, `Person` (auteur et relecteur), `MedicalWebPage` quand c'est pertinent |
| Langues | Paires `hreflang` FR/EN, balise `canonical` |
| Maillage interne | 3 à 5 liens vers des articles du même pilier, 1 lien vers une page de l'app |
| Sitemap | `sitemap-blog.xml` avec `lastModified` égal à la date réelle de l'article, plus un flux RSS |
| Indexation | Ping de l'API IndexNow à la publication (Bing, Yandex) ; Google découvre les articles via le sitemap |
| Performance | ISR Next (pages statiques régénérées à la publication), objectif Lighthouse ≥ 95 |
| Réseaux sociaux | Balises Open Graph et Twitter Card complètes |
| Suivi | Les données Search Console (clics, positions) alimentent `topic_pick` et proposent la mise à jour des articles en perte de vitesse |

## 6. Modèle de données

| Modèle | Champs principaux |
|---|---|
| `Pillar` | slug, nom FR/EN, description, ordre dans la rotation |
| `Source` | url, doi, titre, éditeur, date, résumé, score, pilier |
| `Topic` | titre, mot-clé principal, pilier, statut (`idee` → `brouillon` → `a_relire` → `valide` → `publie` / `rejete`), sources |
| `Article` | topic, langue, slug, chapô, body (MDX), faq (JSON), seo (JSON), cover, cover_alt, author, reviewed_by, scheduled_at, published_at, updated_at |
| `Quote` | texte, auteur, source |
| `GenerationLog` | article, prompt (version), modèle, coût, motif de rejet |

## 7. Seeder initial : 15 articles

Le blog ne doit pas ouvrir vide. Une commande `python manage.py seed_blog` crée les 6 piliers et 15 articles prêts à publier.

- 2 à 3 articles par pilier, en FR et en EN, avec couverture, texte alternatif, FAQ, sources, citations et métadonnées SEO complètes.
- Contenu rédigé une fois, relu, puis versionné en YAML dans `api/seeds/blog/` (`pillars.yaml`, `sources.yaml`, `articles/*.yaml`). La commande ne dépend pas de l'API Claude. Elle tourne à chaque démarrage du conteneur API.
- Exception assumée à la règle des quatre yeux (D27) : les articles de départ sont relus dans le dépôt, puis publiés directement.
- Pas encore d'images de couverture : le site affiche un aplat à la couleur du pilier (images à l'étape 6).
- Commande idempotente : elle repère les articles par slug et ne crée jamais de doublon. L'option `--reset` est refusée en production.
- Dates de publication échelonnées d'une semaine, en remontant depuis le dernier mardi 7 h passé.
- Slugs des piliers : `nutrition`, `cardio`, `sport`, `tracking`, `wellbeing`, `research`.

| # | Pilier | Sujet |
|---|---|---|
| 1 | Nutrition | Protéines : combien selon ton objectif |
| 2 | Nutrition | Décrypter une étiquette en 30 secondes |
| 3 | Nutrition | Jeûne intermittent : ce que dit vraiment la science |
| 4 | Cardio | Zone 2 : le cardio lent qui change tout |
| 5 | Cardio | VFC : l'indicateur de forme méconnu |
| 6 | Cardio | Tension artérielle : 5 habitudes qui la font baisser |
| 7 | Sport | 10 000 pas : mythe ou repère utile ? |
| 8 | Sport | Renforcement musculaire après 40 ans |
| 9 | Sport | Programme débutant : 4 semaines pour s'y mettre |
| 10 | Suivi santé | Le poids ne dit pas tout : tour de taille et composition |
| 11 | Suivi santé | Fréquence cardiaque au repos : ce qu'elle dit de ta forme |
| 12 | Bien-être | Sommeil et prise de poids : le lien prouvé |
| 13 | Bien-être | Stress et cortisol : comprendre pour agir |
| 14 | Veille | Les wearables santé en 2026 : ce qui est utile, ce qui est gadget |
| 15 | Veille | Glycémie en continu chez les non-diabétiques : intérêt ou effet de mode ? |

## 8. Le blog dans l'application mobile

### 8.1 Carrousel sur l'accueil

En bas de l'écran d'accueil, une section « À lire » :

- liste horizontale des 8 derniers articles (cartes de 248 px : la suivante reste visible) ;
- chaque carte affiche la couverture (ou l'aplat du pilier), le pilier, le titre sur 3 lignes et le temps de lecture ;
- un lien « Tout voir » ouvre l'onglet ou l'écran Blog ;
- squelette de chargement ; section masquée s'il n'y a aucun article ou si le blog ne répond pas (l'accueil n'en dépend pas) ; tirer pour rafraîchir recharge aussi le carrousel ;
- articles servis dans la langue de l'app.

### 8.2 Écrans

- **Liste du blog** : filtres par pilier (puces), pagination infinie, tirer pour rafraîchir.
- **Article** : rendu natif du contenu (titres, citations, encadré « À retenir », FAQ dépliable, sources cliquables), bouton like, partage (lien web de l'article), puis section commentaires.
- **Liens** : `omeo://blog/{slug}?comment={id}` (notification de réponse) ouvre l'article et fait défiler jusqu'aux commentaires. Sur Android, `https://my-omeo.app/{langue}/blog/...` ouvre l'app si elle est installée (App Links) : le site publie `/.well-known/assetlinks.json` à partir de `ANDROID_CERT_SHA256` (empreintes du certificat Play App Signing). Reste à faire pour iOS : Associated Domains (entitlement et `apple-app-site-association`), qui demandent l'identifiant d'équipe Apple.

## 9. Commentaires, likes et réponses

Disponibles dans l'app et sur le site. Lire est ouvert à tous ; liker et commenter demandent un compte.

### 9.1 Likes

- Un like par utilisateur et par article (contrainte d'unicité en base) ; un second appui retire le like.
- Mise à jour optimiste dans l'interface, compteur dénormalisé sur `Article.likes_count` et mis à jour par transaction.
- Likes aussi possibles sur les commentaires.

### 9.2 Commentaires et réponses

- Un seul niveau de réponse (comme sur Instagram ou YouTube) : une réponse à une réponse se rattache au commentaire racine et mentionne `@prénom`. Plus lisible sur mobile.
- Tri : commentaires du plus récent au plus ancien (pagination par curseur stable, un nouveau commentaire apparaît en tête) ; réponses dans l'ordre chronologique, repliées au-delà de 2 (« Voir les 5 réponses »).
- L'auteur peut modifier son commentaire pendant 15 minutes (mention « modifié ») et le supprimer à tout moment. Un commentaire supprimé qui a des réponses devient « Commentaire supprimé ».
- Texte brut uniquement, 1 000 caractères maximum, liens non cliquables pour décourager le spam.
- Notification push à l'auteur d'un commentaire quand quelqu'un lui répond (désactivable dans les réglages).

### 9.3 Modération

- Limites de débit : 5 commentaires par minute et 50 par jour par utilisateur.
- Filtre automatique (liste de mots et détection de spam) : un commentaire suspect passe au statut `en_attente` et n'est visible que de son auteur.
- Bouton « Signaler » ; au-delà de 3 signalements, le commentaire est masqué en attendant une modération.
- File de modération dans l'admin : approuver, masquer, supprimer, bannir des commentaires.
- Les commentaires ne sont pas indexés en SEO (chargés côté client sur le site), pour éviter que du spam nuise au référencement. Le nombre de commentaires peut alimenter `interactionStatistic` dans le JSON-LD.

### 9.4 Données

| Modèle | Champs principaux |
|---|---|
| `ArticleLike` | user, article, created_at (unique user + article) |
| `Comment` | article, user, parent (nul pour un commentaire racine), reply_to_user, body, status (`visible`, `en_attente`, `masque`, `supprime`), likes_count, edited_at, created_at |
| `CommentLike` | user, comment, created_at (unique) |
| `CommentReport` | user, comment, motif, created_at (unique) |

Endpoints (contrats OpenAPI dans `contracts/`) :

```
GET    /blog/articles?pillar=&cursor=           liste paginée
GET    /blog/articles/home                      8 derniers articles, pour le carrousel
GET    /blog/articles/{slug}
PUT    /blog/articles/{slug}/like               ajoute le like (idempotent)
DELETE /blog/articles/{slug}/like               retire le like (idempotent)
GET    /blog/articles/{slug}/comments?cursor=
POST   /blog/articles/{slug}/comments           body, parent_id facultatif
GET    /blog/comments/{id}/replies              toutes les réponses d'une racine
PATCH  /blog/comments/{id}                      modification par l'auteur (15 min)
DELETE /blog/comments/{id}
PUT    /blog/comments/{id}/like                 et DELETE pour retirer
POST   /blog/comments/{id}/report
```

## 10. Sécurité et conformité

- La clé de l'API Claude et les clés des services d'images sont stockées dans `.env`, jamais dans le dépôt.
- Le HTML est nettoyé (sanitize) au rendu du MDX.
- Les endpoints d'écriture sont réservés à l'admin (permissions staff).
- Les droits des images sont respectés : licence enregistrée et crédit affiché.
- Avertissement médical sur chaque article. Aucune donnée d'utilisateur n'est envoyée au modèle.

- Commentaires : suppression de compte = suppression ou anonymisation des commentaires (RGPD).

## 11. Plan de réalisation

1. **Socle** : modèles, API, pages `/blog` Next avec le SEO complet, seeder des 15 articles.
2. **Interactions** : likes, commentaires, réponses, signalements, limites de débit.
3. **Mobile** : carrousel sur l'accueil, liste, écran article, commentaires, liens profonds.
4. **Admin** : relecture et publication, file de modération.
5. **Bot** : `veille_scan`, `topic_pick`, `draft_generate`.
6. **Images** : couverture, image Open Graph, IndexNow.
7. **Boucle de suivi** : Search Console et mises à jour des articles.

## 12. Décisions à prendre

- **Relecteur** : idéalement un profil santé pour la mention « relu par ». Gros atout pour le SEO santé.
- **Images** : génération par IA ou banque d'images ?
- **Validation humaine obligatoire** : recommandée, car Google pénalise les contenus santé générés sans relecture.
- **Budget** : coût mensuel de l'API Claude et des images (estimation à faire à l'étape 3).

## Ce qui reste

- iOS : Associated Domains (`applinks:my-omeo.app`) et fichier `apple-app-site-association` pour ouvrir les articles dans l'app.
- Configurer en production : `ANDROID_CERT_SHA256` (site), `INDEXNOW_KEY` (API et site), `SEARCH_CONSOLE_SERVICE_ACCOUNT_JSON` (API), clé Unsplash (admin), `ai.blog_model`.
- Admin : écran des idées de sujets et des suggestions de mise à jour (`Topic`), statistiques Search Console sur la fiche article.
- Veille : Google Trends et sociétés savantes.

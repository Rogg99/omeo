# Blog Omeo et bot « Omeo Fit »

> Statut : proposition (2026-12-13). Un article par semaine, généré en brouillon par un bot interne, relu par un humain, publié avec un SEO entièrement automatisé.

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

## 7. Sécurité et conformité

- La clé de l'API Claude et les clés des services d'images sont stockées dans `.env`, jamais dans le dépôt.
- Le HTML est nettoyé (sanitize) au rendu du MDX.
- Les endpoints d'écriture sont réservés à l'admin (permissions staff).
- Les droits des images sont respectés : licence enregistrée et crédit affiché.
- Avertissement médical sur chaque article. Aucune donnée d'utilisateur n'est envoyée au modèle.

## 8. Plan de réalisation

1. **Socle** : modèles, API, pages `/blog` Next avec le SEO complet ; premiers articles écrits à la main.
2. **Admin** : écran de relecture et de publication.
3. **Bot** : `veille_scan`, `topic_pick`, `draft_generate`.
4. **Images** : couverture, image Open Graph, IndexNow.
5. **Boucle de suivi** : Search Console et mises à jour des articles.

## 9. Décisions à prendre

- **Relecteur** : idéalement un profil santé pour la mention « relu par ». Gros atout pour le SEO santé.
- **Images** : génération par IA ou banque d'images ?
- **Validation humaine obligatoire** : recommandée, car Google pénalise les contenus santé générés sans relecture.
- **Budget** : coût mensuel de l'API Claude et des images (estimation à faire à l'étape 3).

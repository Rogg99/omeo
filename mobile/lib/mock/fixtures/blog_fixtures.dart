import 'package:omeo_api/omeo_api.dart';

/// Articles de démonstration (fr et en), sans image : la couverture affiche
/// l'aplat de la rubrique.
typedef _Text = ({String fr, String en});

typedef BlogArticleFixture = ({
  String id,
  String pillar,
  _Text slug,
  _Text title,
  _Text excerpt,
  _Text body,
  int daysAgo,
});

const Map<String, ({String color, _Text name})> _pillars = {
  'sport': (color: '#2F7D5B', name: (fr: 'Sport', en: 'Sport')),
  'nutrition': (color: '#C0662B', name: (fr: 'Nutrition', en: 'Nutrition')),
  'wellbeing': (color: '#6B5CA5', name: (fr: 'Bien-être', en: 'Wellbeing')),
};

const _Text _body = (
  fr: '''
## Ce que disent les études

Marcher **7 000 à 8 000 pas** par jour suffit déjà à réduire nettement le risque cardiovasculaire, selon [une méta-analyse](https://www.thelancet.com/).

- Commence par 10 minutes après chaque repas
- Monte les escaliers quand c'est possible
- Note tes progrès dans Omeo

> Chaque pas compte, surtout le premier.

| Pas par jour | Effet observé |
|---|---|
| 4 000 | Bénéfice mesurable |
| 8 000 | Risque nettement réduit |
''',
  en: '''
## What studies say

Walking **7,000 to 8,000 steps** a day already lowers cardiovascular risk markedly, according to [a meta-analysis](https://www.thelancet.com/).

- Start with 10 minutes after each meal
- Take the stairs when you can
- Track your progress in Omeo

> Every step counts, especially the first one.

| Steps per day | Observed effect |
|---|---|
| 4,000 | Measurable benefit |
| 8,000 | Clearly lower risk |
''',
);

const List<BlogArticleFixture> blogArticleFixtures = [
  (
    id: '0193b000-0000-7000-8000-000000000001',
    pillar: 'sport',
    slug: (
      fr: '10000-pas-par-jour-mythe-ou-repere',
      en: '10000-steps-a-day-myth-or-target',
    ),
    title: (
      fr: '10 000 pas par jour : mythe ou repère utile ?',
      en: '10,000 steps a day: myth or useful target?',
    ),
    excerpt: (
      fr: "D'où vient ce chiffre, et combien de pas suffisent vraiment.",
      en: 'Where the number comes from, and how many steps really matter.',
    ),
    body: _body,
    daysAgo: 2,
  ),
  (
    id: '0193b000-0000-7000-8000-000000000002',
    pillar: 'nutrition',
    slug: (
      fr: 'fibres-le-nutriment-oublie',
      en: 'fiber-the-forgotten-nutrient',
    ),
    title: (
      fr: 'Les fibres, le nutriment oublié',
      en: 'Fiber, the forgotten nutrient',
    ),
    excerpt: (
      fr: 'Pourquoi viser 30 g par jour, et où les trouver dans nos plats.',
      en: 'Why aim for 30 g a day, and where to find it in our dishes.',
    ),
    body: _body,
    daysAgo: 9,
  ),
  (
    id: '0193b000-0000-7000-8000-000000000003',
    pillar: 'wellbeing',
    slug: (fr: 'mieux-dormir-en-7-gestes', en: 'sleep-better-in-7-steps'),
    title: (fr: 'Mieux dormir en 7 gestes', en: 'Sleep better in 7 steps'),
    excerpt: (
      fr: 'Des habitudes simples, validées par la recherche.',
      en: 'Simple habits, backed by research.',
    ),
    body: _body,
    daysAgo: 16,
  ),
];

String _pick(_Text text, String lang) => lang == 'fr' ? text.fr : text.en;

BlogPillarRef blogPillarRef(String slug, String lang) {
  final p = _pillars[slug]!;
  return BlogPillarRef(slug: slug, name: _pick(p.name, lang), color: p.color);
}

List<BlogPillar> blogPillarsFixture(String lang) => [
  for (final MapEntry(key: slug, value: p) in _pillars.entries)
    BlogPillar(
      slug: slug,
      name: _pick(p.name, lang),
      color: p.color,
      description: '',
      articlesCount: blogArticleFixtures.where((a) => a.pillar == slug).length,
    ),
];

DateTime _date(int daysAgo) =>
    DateTime.now().toUtc().subtract(Duration(days: daysAgo));

BlogArticleSummary blogSummaryFixture(
  BlogArticleFixture a,
  String lang, {
  required int likes,
  required int comments,
}) => BlogArticleSummary(
  id: a.id,
  slug: _pick(a.slug, lang),
  locale: lang == 'fr' ? 'fr' : 'en',
  pillar: blogPillarRef(a.pillar, lang),
  title: _pick(a.title, lang),
  excerpt: _pick(a.excerpt, lang),
  cover: null,
  coverAlt: '',
  readingMinutes: 4,
  publishedAt: _date(a.daysAgo),
  updatedAt: _date(a.daysAgo),
  likesCount: likes,
  commentsCount: comments,
);

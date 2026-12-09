import 'package:omeo/mock/fixtures/meals_fixtures.dart' show ndoleRecipeId;
import 'package:omeo_api/omeo_api.dart';

/// Recettes, plantes et conseils des maquettes (07-contenus.js). Les apports
/// par portion sont ceux que l'API renverrait.

export 'package:omeo/mock/fixtures/meals_fixtures.dart' show ndoleRecipeId;

const poissonBraiseRecipeId = '3c4d5e6f-0004-4000-8000-000000000002';
const sauceGomboRecipeId = '3c4d5e6f-0004-4000-8000-000000000003';
const yassaRecipeId = '3c4d5e6f-0004-4000-8000-000000000004';
const saladeFonioRecipeId = '3c4d5e6f-0004-4000-8000-000000000005';

const baobabId = '4d5e6f70-0005-4000-8000-000000000001';
const moringaId = '4d5e6f70-0005-4000-8000-000000000002';
const bissapId = '4d5e6f70-0005-4000-8000-000000000003';

const _media = 'https://media.mock.omeo';

Map<String, Object?> _image(String name) => {
  'url': '$_media/content/$name.jpg',
};

typedef _Recipe = ({
  String id,
  String name,
  String country,
  String photo,
  int minutes,
  String difficulty,
  int kcal,
  List<(String, String)> tags,
  bool plus,
});

const List<_Recipe> _recipes = [
  (
    id: ndoleRecipeId,
    name: 'Ndolé allégé aux crevettes',
    country: 'Cameroun',
    photo: 'ndole',
    minutes: 45,
    difficulty: 'medium',
    kcal: 430,
    tags: [('high_protein', 'Riche en protéines'), ('healthy', 'Healthy')],
    plus: false,
  ),
  (
    id: poissonBraiseRecipeId,
    name: 'Poisson braisé',
    country: "Côte d'Ivoire",
    photo: 'poisson',
    minutes: 35,
    difficulty: 'easy',
    kcal: 380,
    tags: [('high_protein', 'Riche en protéines')],
    plus: false,
  ),
  (
    id: sauceGomboRecipeId,
    name: 'Sauce gombo légère',
    country: "Côte d'Ivoire",
    photo: 'gombo',
    minutes: 40,
    difficulty: 'easy',
    kcal: 290,
    tags: [('fiber', 'Riche en fibres')],
    plus: true,
  ),
  (
    id: yassaRecipeId,
    name: 'Yassa poulet',
    country: 'Sénégal',
    photo: 'yassa',
    minutes: 50,
    difficulty: 'medium',
    kcal: 520,
    tags: [('high_protein', 'Riche en protéines')],
    plus: false,
  ),
  (
    id: saladeFonioRecipeId,
    name: 'Salade de fonio',
    country: 'Mali',
    photo: 'fonio',
    minutes: 20,
    difficulty: 'easy',
    kcal: 340,
    tags: [('vegetarian', 'Végétarien')],
    plus: true,
  ),
];

Map<String, Object?> _recipeSummary(
  _Recipe r, {
  required bool plusUser,
  required bool favorite,
}) => {
  'id': r.id,
  'name': r.name,
  'country': r.country,
  'image': _image(r.photo),
  'total_minutes': r.minutes,
  'difficulty': r.difficulty,
  'kcal_per_serving': r.kcal,
  'tags': [for (final t in r.tags) t.$1],
  'tag_labels': [for (final t in r.tags) t.$2],
  'is_favorite': favorite,
  'locked': r.plus && !plusUser,
};

/// Résumé JSON d'une recette, pour les fixtures d'autres modules.
Map<String, Object?> recipeSummaryJson(String id, {required bool plus}) =>
    _recipeSummary(
      _recipes.firstWhere((r) => r.id == id),
      plusUser: plus,
      favorite: false,
    );

/// Liste des recettes (GET /recipes), filtrée comme le ferait l'API.
List<RecipeSummary> recipesFixture({
  required bool plus,
  required Set<String> favorites,
  String? query,
  int? maxMinutes,
  bool onlyFavorites = false,
}) => [
  for (final r in _recipes)
    if ((query == null || r.name.toLowerCase().contains(query.toLowerCase())) &&
        (maxMinutes == null || r.minutes <= maxMinutes) &&
        (!onlyFavorites || favorites.contains(r.id)))
      RecipeSummary.fromJson(
        _recipeSummary(
          r,
          plusUser: plus,
          favorite: favorites.contains(r.id),
        ),
      ),
];

/// Fiche recette (GET /recipes/{id}) ; `null` si elle n'existe pas.
RecipeDetail? recipeFixture(
  String id, {
  required bool plus,
  required bool favorite,
}) {
  final r = _recipes.where((r) => r.id == id).firstOrNull;
  if (r == null) return null;
  final ndole = r.id == ndoleRecipeId;
  return RecipeDetail.fromJson({
    ..._recipeSummary(r, plusUser: plus, favorite: favorite),
    'description': ndole
        ? 'La version légère du grand classique camerounais.'
        : 'Une recette locale, simple et équilibrée.',
    'prep_minutes': 15,
    'cook_minutes': r.minutes - 15,
    'servings': 4,
    'ingredients': ndole
        ? [
            {'label': 'Feuilles de ndolé lavées', 'grams': 500},
            {'label': 'Crevettes décortiquées', 'grams': 400},
            {'label': 'Arachides crues', 'grams': 150},
            {'label': 'Oignons (2)'},
            {'label': 'Huile de palme (2 c. à soupe)'},
          ]
        : [
            {'label': 'Ingrédient principal', 'grams': 600},
            {'label': 'Oignons (2)'},
            {'label': 'Tomates', 'grams': 200},
          ],
    'steps': ndole
        ? [
            {
              'order': 1,
              'text':
                  'Faire bouillir les feuilles 10 min, égoutter et presser '
                  "pour retirer l'amertume.",
            },
            {
              'order': 2,
              'text':
                  'Griller légèrement les arachides, puis les mixer en pâte '
                  "avec un peu d'eau.",
            },
            {
              'order': 3,
              'text': "Faire revenir oignons et crevettes dans l'huile, 5 min.",
            },
          ]
        : [
            {'order': 1, 'text': 'Préparer et couper les ingrédients.'},
            {'order': 2, 'text': 'Cuire à feu doux en remuant.'},
          ],
    'nutrients_per_serving': ndole
        ? {
            'kcal': 430,
            'protein_g': 34,
            'carbs_g': 16,
            'fat_g': 24,
            'fiber_g': 9,
          }
        : {'kcal': r.kcal, 'protein_g': 24, 'carbs_g': 40, 'fat_g': 14},
    'related_plants': ndole
        ? [_plantSummary(_plants.first, favorite: false)]
        : <Object?>[],
  });
}

typedef _Plant = ({
  String id,
  String name,
  String scientific,
  String photo,
  List<String> tags,
});

const List<_Plant> _plants = [
  (
    id: baobabId,
    name: 'Baobab',
    scientific: 'Adansonia digitata',
    photo: 'baobab',
    tags: ['traditional_use', 'nutritional_support', 'caution'],
  ),
  (
    id: moringaId,
    name: 'Moringa',
    scientific: 'Moringa oleifera',
    photo: 'moringa',
    tags: ['nutritional_support', 'traditional_use'],
  ),
  (
    id: bissapId,
    name: 'Bissap (hibiscus)',
    scientific: 'Hibiscus sabdariffa',
    photo: 'bissap',
    tags: ['traditional_use', 'caution'],
  ),
];

Map<String, Object?> _plantSummary(_Plant p, {required bool favorite}) => {
  'id': p.id,
  'common_name': p.name,
  'scientific_name': p.scientific,
  'image': _image(p.photo),
  'tags': p.tags,
  'is_favorite': favorite,
};

/// Liste des plantes (GET /plants), filtrée comme le ferait l'API.
List<PlantSummary> plantsFixture({
  required Set<String> favorites,
  String? query,
  String? tag,
  bool onlyFavorites = false,
}) => [
  for (final p in _plants)
    if ((query == null || p.name.toLowerCase().contains(query.toLowerCase())) &&
        (tag == null || p.tags.contains(tag)) &&
        (!onlyFavorites || favorites.contains(p.id)))
      PlantSummary.fromJson(
        _plantSummary(p, favorite: favorites.contains(p.id)),
      ),
];

/// Fiche plante (GET /plants/{id}).
PlantDetail? plantFixture(
  String id, {
  required bool favorite,
  required bool plus,
}) {
  final p = _plants.where((p) => p.id == id).firstOrNull;
  if (p == null) return null;
  return PlantDetail.fromJson({
    ..._plantSummary(p, favorite: favorite),
    'traditional_use':
        'La pulpe est utilisée depuis des générations dans les boissons '
        '(bouye), desserts et collations ; les feuilles et graines entrent '
        'dans certaines sauces selon les régions.',
    'nutritional_benefits':
        'Pulpe riche en fibres solubles, en vitamine C et en potassium. Les '
        'fibres contribuent à la satiété et au confort digestif.',
    'precautions':
        'Riche en fibres : à introduire progressivement. Les boissons '
        'préparées sont souvent très sucrées.',
    'contraindications': [
      {'code': 'pregnancy', 'label': 'Grossesse'},
      {'code': 'kidney_failure', 'label': 'Insuffisance rénale'},
    ],
    'disclaimer': 'Contenu informatif, qui ne remplace pas un avis médical.',
    'related_recipes': [
      _recipeSummary(_recipes[4], plusUser: plus, favorite: false),
    ],
  });
}

/// Prévention (GET /me/prevention) : conseils déclenchés par l'API, ou état
/// « pas assez de données » avec les conseils de base.
PreventionOverview preventionFixture({
  required bool plus,
  required bool enoughData,
  required Set<String> readTips,
}) {
  Map<String, Object?> tip(
    String id,
    String topic,
    String title,
    String body, {
    List<Map<String, Object?>> recipes = const [],
    List<Map<String, Object?>> plants = const [],
  }) => {
    'id': id,
    'topic': topic,
    'title': title,
    'body': body,
    'tier': 'free',
    'read': readTips.contains(id),
    'related_recipes': recipes,
    'related_plants': plants,
  };

  if (!enoughData) {
    return PreventionOverview.fromJson({
      'state': 'not_enough_data',
      'tips': [
        tip(
          '5e6f7081-0006-4000-8000-000000000011',
          'water',
          "Boire avant d'avoir soif",
          'Un verre au réveil, un à chaque repas.',
        ),
        tip(
          '5e6f7081-0006-4000-8000-000000000012',
          'salt',
          'Le sel caché dans les cubes',
          'Un cube de bouillon contient environ 2 g de sel.',
        ),
        tip(
          '5e6f7081-0006-4000-8000-000000000013',
          'fiber',
          'Des fibres à chaque repas',
          'Gombo, haricots, fonio : des fibres locales et faciles.',
        ),
      ],
      'weekly_report_locked': !plus,
    });
  }
  return PreventionOverview.fromJson({
    'state': 'ok',
    'tips': [
      tip(
        '5e6f7081-0006-4000-8000-000000000001',
        'salt',
        'Sel : 3 jours au-dessus de 5 g',
        'Le cube de bouillon est souvent en cause. Voici comment en mettre '
            'moitié moins sans perdre le goût.',
        recipes: [_recipeSummary(_recipes[2], plusUser: plus, favorite: false)],
      ),
      tip(
        '5e6f7081-0006-4000-8000-000000000002',
        'fiber',
        'Fibres : 14 g sur 30 g',
        'Ajoute du gombo, des haricots ou du fonio à un repas par jour.',
        plants: [_plantSummary(_plants.first, favorite: false)],
      ),
      tip(
        '5e6f7081-0006-4000-8000-000000000003',
        'water',
        'Hydratation en hausse',
        '5 jours à plus de 2 L. Continue !',
      ),
    ],
    'weekly_report_locked': !plus,
  });
}

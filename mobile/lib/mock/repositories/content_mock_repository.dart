import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/features/content/data/content_repository.dart';
import 'package:omeo/mock/fixtures/content_fixtures.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo_api/omeo_api.dart';

final class _ContentState {
  final recipeFavorites = <String>{};
  final plantFavorites = <String>{};

  /// Conseils déjà lus (seul le premier est nouveau au départ).
  final readTips = <String>{
    '5e6f7081-0006-4000-8000-000000000002',
    '5e6f7081-0006-4000-8000-000000000003',
  };
}

/// Recettes, plantes et prévention simulées. Free voit certaines recettes
/// verrouillées ; une journée vide ou un premier lancement n'ont pas assez
/// de données pour la prévention.
final class ContentMockRepository implements ContentRepository {
  ContentMockRepository(this._backend);

  final MockBackend _backend;

  bool get _plus =>
      _backend.scenario == MockScenario.plus ||
      _backend.scenario == MockScenario.trial;

  _ContentState get _state =>
      (_backend.state['content'] ??= _ContentState()) as _ContentState;

  static const _notFound = ProblemFailure(status: 404, code: 'not_found');

  @override
  Future<List<RecipeSummary>> listRecipes(RecipeFilter filter) => _backend.call(
    () => recipesFixture(
      plus: _plus,
      favorites: _state.recipeFavorites,
      query: filter.query,
      maxMinutes: filter.maxMinutes,
      onlyFavorites: filter.favorites,
    ),
  );

  @override
  Future<RecipeDetail> getRecipe(String id) => _backend.call(() {
    final r = recipeFixture(
      id,
      plus: _plus,
      favorite: _state.recipeFavorites.contains(id),
    );
    if (r == null) throw _notFound;
    return r;
  });

  @override
  Future<void> setRecipeFavorite(String id, {required bool favorite}) =>
      _backend.call(() {
        favorite
            ? _state.recipeFavorites.add(id)
            : _state.recipeFavorites.remove(id);
      });

  @override
  Future<List<PlantSummary>> listPlants(PlantFilter filter) => _backend.call(
    () => plantsFixture(
      favorites: _state.plantFavorites,
      query: filter.query,
      tag: filter.tag,
      onlyFavorites: filter.favorites,
    ),
  );

  @override
  Future<PlantDetail> getPlant(String id) => _backend.call(() {
    final p = plantFixture(
      id,
      favorite: _state.plantFavorites.contains(id),
      plus: _plus,
    );
    if (p == null) throw _notFound;
    return p;
  });

  @override
  Future<void> setPlantFavorite(String id, {required bool favorite}) =>
      _backend.call(() {
        favorite
            ? _state.plantFavorites.add(id)
            : _state.plantFavorites.remove(id);
      });

  @override
  Future<PreventionOverview> getPrevention() => _backend.call(
    () => preventionFixture(
      plus: _plus,
      enoughData:
          _backend.scenario != MockScenario.emptyDay &&
          _backend.scenario != MockScenario.firstLaunch,
      readTips: _state.readTips,
    ),
  );

  @override
  Future<void> markTipRead(String id) =>
      _backend.call(() => _state.readTips.add(id));
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo_api/omeo_api.dart';

/// Filtres des recettes (REC-01).
typedef RecipeFilter = ({String? query, int? maxMinutes, bool favorites});

/// Filtres des plantes (PLA-01).
typedef PlantFilter = ({String? query, String? tag, bool favorites});

/// Recettes, plantes et prévention : contenus de l'équipe, apports et
/// conseils calculés par l'API.
abstract interface class ContentRepository {
  Future<List<RecipeSummary>> listRecipes(RecipeFilter filter);

  Future<RecipeDetail> getRecipe(String id);

  Future<void> setRecipeFavorite(String id, {required bool favorite});

  Future<List<PlantSummary>> listPlants(PlantFilter filter);

  Future<PlantDetail> getPlant(String id);

  Future<void> setPlantFavorite(String id, {required bool favorite});

  Future<PreventionOverview> getPrevention();

  /// Marque un conseil comme lu.
  Future<void> markTipRead(String id);
}

/// Implémentation sur l'API réelle.
final class ContentApiRepository implements ContentRepository {
  const ContentApiRepository(this._api);

  final ContentApi _api;

  @override
  Future<List<RecipeSummary>> listRecipes(RecipeFilter filter) async =>
      (await guardApi(
        () => _api.listRecipes(
          q: filter.query,
          maxMinutes: filter.maxMinutes,
          favorites: filter.favorites ? true : null,
        ),
      )).results;

  @override
  Future<RecipeDetail> getRecipe(String id) =>
      guardApi(() => _api.getRecipe(id: id));

  @override
  Future<void> setRecipeFavorite(String id, {required bool favorite}) =>
      guardApi(
        () => favorite
            ? _api.favoriteRecipe(id: id)
            : _api.unfavoriteRecipe(id: id),
      );

  @override
  Future<List<PlantSummary>> listPlants(PlantFilter filter) async =>
      (await guardApi(
        () => _api.listPlants(
          q: filter.query,
          tag: filter.tag,
          favorites: filter.favorites ? true : null,
        ),
      )).results;

  @override
  Future<PlantDetail> getPlant(String id) =>
      guardApi(() => _api.getPlant(id: id));

  @override
  Future<void> setPlantFavorite(String id, {required bool favorite}) =>
      guardApi(
        () => favorite
            ? _api.favoritePlant(id: id)
            : _api.unfavoritePlant(id: id),
      );

  @override
  Future<PreventionOverview> getPrevention() => guardApi(_api.getPrevention);

  @override
  Future<void> markTipRead(String id) => guardApi(
    () => _api.updateUserTip(
      id: id,
      updateUserTipRequest: UpdateUserTipRequest(read: true),
    ),
  );
}

/// Dépôt des contenus. Le flavor mock le remplace par sa version simulée.
final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => ContentApiRepository(ref.watch(omeoApiProvider).getContentApi()),
);

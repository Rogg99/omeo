import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo/core/offline/read_cache.dart';
import 'package:omeo/features/content/data/content_repository.dart';
import 'package:omeo/features/meals/application/dish_controller.dart'
    show DishPortion;
import 'package:omeo/features/meals/application/meal_writer.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';

/// Recettes filtrées (REC-01).
// Le type d'une famille de providers n'est pas exporté par Riverpod 3.
// ignore: specify_nonobvious_property_types
final recipesProvider = FutureProvider.autoDispose
    .family<List<RecipeSummary>, RecipeFilter>(
      (ref, filter) => cachedLoad(
        ref,
        () => ref.watch(contentRepositoryProvider).listRecipes(filter),
      ),
    );

/// Fiche recette (REC-02, REC-03).
// ignore: specify_nonobvious_property_types
final recipeProvider = FutureProvider.autoDispose.family<RecipeDetail, String>(
  (ref, id) =>
      cachedLoad(ref, () => ref.watch(contentRepositoryProvider).getRecipe(id)),
);

/// Plantes filtrées (PLA-01).
// ignore: specify_nonobvious_property_types
final plantsProvider = FutureProvider.autoDispose
    .family<List<PlantSummary>, PlantFilter>(
      (ref, filter) => cachedLoad(
        ref,
        () => ref.watch(contentRepositoryProvider).listPlants(filter),
      ),
    );

/// Fiche plante (PLA-02).
// ignore: specify_nonobvious_property_types
final plantProvider = FutureProvider.autoDispose.family<PlantDetail, String>(
  (ref, id) =>
      cachedLoad(ref, () => ref.watch(contentRepositoryProvider).getPlant(id)),
);

/// Prévention (PRV-01, PRV-02).
final FutureProvider<PreventionOverview> preventionProvider =
    FutureProvider.autoDispose(
      (ref) => cachedLoad(
        ref,
        () => ref.watch(contentRepositoryProvider).getPrevention(),
      ),
    );

/// Écritures des contenus : favoris, conseils lus, ajout d'une recette au
/// journal (direct ou mis en file sans réseau).
class ContentActions {
  ContentActions(this._ref);

  final Ref _ref;

  ContentRepository get _repo => _ref.read(contentRepositoryProvider);

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiFailure catch (e) {
      _ref.read(globalErrorBusProvider).report(e);
      rethrow;
    }
  }

  Future<void> setRecipeFavorite(String id, {required bool favorite}) async {
    await _guard(() => _repo.setRecipeFavorite(id, favorite: favorite));
    _ref
      ..invalidate(recipesProvider)
      ..invalidate(recipeProvider(id));
  }

  Future<void> setPlantFavorite(String id, {required bool favorite}) async {
    await _guard(() => _repo.setPlantFavorite(id, favorite: favorite));
    _ref
      ..invalidate(plantsProvider)
      ..invalidate(plantProvider(id));
  }

  /// Marque un conseil lu ; sans conséquence visible en cas d'échec.
  Future<void> markTipRead(String id) async {
    try {
      await _repo.markTipRead(id);
      _ref.invalidate(preventionProvider);
    } on ApiFailure {
      return;
    }
  }

  /// REC-04 : la recette entre au journal ; l'API calcule les apports.
  Future<MealSaveOutcome> addToJournal({
    required String recipeId,
    required DishPortion portion,
    required MealType mealType,
  }) => _guard(
    () => _ref
        .read(mealWriterProvider)
        .save(
          MealInput(
            source_: MealInputSource_Enum.recipe,
            mealType: mealType,
            recipeId: recipeId,
            portions: portion.value,
          ),
        ),
  );
}

final Provider<ContentActions> contentActionsProvider = Provider(
  ContentActions.new,
);

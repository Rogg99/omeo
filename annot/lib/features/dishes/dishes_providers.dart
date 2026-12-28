import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:omeo_annot/app/providers.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_api/omeo_api.dart';

/// Période des vues F1 et F2.
enum DishPeriod {
  day('day'),
  week('week')
  ;

  const DishPeriod(this.value);

  final String value;

  static DishPeriod parse(String? value) => value == week.value ? week : day;
}

/// Plats de la période (F1, F2), relus à chaque ouverture de l'onglet.
final FutureProviderFamily<AnnotationDishes, DishPeriod> dishesProvider =
    FutureProvider.autoDispose.family<AnnotationDishes, DishPeriod>(
      (ref, period) => ref
          .read(annotRepositoryProvider)
          .dishes(period: period.value, tz: ref.read(deviceTimezoneProvider)),
    );

/// Détail d'un plat sur la période (F3).
final FutureProviderFamily<AnnotationDishDetail, (String, DishPeriod)>
dishProvider = FutureProvider.autoDispose
    .family<AnnotationDishDetail, (String, DishPeriod)>(
      (ref, args) => ref
          .read(annotRepositoryProvider)
          .dish(
            args.$1,
            period: args.$2.value,
            tz: ref.read(deviceTimezoneProvider),
          ),
    );

/// Filtres par puces de F1 (pas de recherche texte).
enum DishFilter { disputed, fewReviews, isNew }

/// Moins de 3 avis : le seuil d'un verdict (ANNOTATION_VERDICT_MIN_AGREE).
const fewReviewsBelow = 3;

bool matchesFilter(AnnotationDishSummary dish, DishFilter? filter) =>
    switch (filter) {
      null => true,
      DishFilter.disputed => dish.state == AnnotationDishState.disputed,
      DishFilter.fewReviews => dish.reviewsCount < fewReviewsBelow,
      DishFilter.isNew => dish.isNew,
    };

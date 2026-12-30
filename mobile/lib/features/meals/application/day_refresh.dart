import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/features/tracking/application/home_controller.dart';
import 'package:omeo/features/tracking/application/tracking_controllers.dart';

/// Recharge les vues du jour (accueil, journal) après l'écriture d'un repas :
/// leurs totaux sont calculés par l'API.
void refreshDayViews(Ref ref) {
  ref
    ..invalidate(homeProvider)
    ..invalidate(dayDetailProvider);
}

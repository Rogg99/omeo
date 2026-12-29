import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/app/navigation/feature_routes.dart';
import 'package:omeo/features/marketing/presentation/weekly_card_screen.dart';

/// Chemins ouverts par les notifications du moteur marketing.
abstract final class MarketingPaths {
  /// `omeo://weekly-card`.
  static const weeklyCard = '/weekly-card';

  /// `omeo://survey`.
  static const survey = '/survey';
}

/// Routes du rapprochement client : carte de la semaine et sondage.
FeatureRoutes marketingRoutes(Ref ref) => FeatureRoutes(
  routes: [
    GoRoute(
      path: MarketingPaths.weeklyCard,
      builder: (context, state) => WeeklyCardScreen(onBack: context.pop),
    ),
    GoRoute(
      path: MarketingPaths.survey,
      builder: (context, state) => SurveyScreen(onBack: context.pop),
    ),
  ],
);

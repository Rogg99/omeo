import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/app/navigation/feature_routes.dart';
import 'package:omeo/features/marketing/presentation/weekly_card_screen.dart';
import 'package:omeo/features/marketing/presentation/year_review_screen.dart';

/// Chemins ouverts par les notifications du moteur marketing.
abstract final class MarketingPaths {
  /// `omeo://weekly-card`.
  static const weeklyCard = '/weekly-card';

  /// `omeo://survey`.
  static const survey = '/survey';

  /// `omeo://year-review`.
  static const yearReview = '/year-review';
}

/// Routes du rapprochement client : carte de la semaine et sondage.
FeatureRoutes marketingRoutes(Ref ref) => FeatureRoutes(
  routes: [
    GoRoute(
      path: MarketingPaths.weeklyCard,
      builder: (context, state) => WeeklyCardScreen(onBack: context.pop),
    ),
    GoRoute(
      path: MarketingPaths.yearReview,
      builder: (context, state) => YearReviewScreen(onBack: context.pop),
    ),
    GoRoute(
      path: MarketingPaths.survey,
      builder: (context, state) => SurveyScreen(onBack: context.pop),
    ),
  ],
);

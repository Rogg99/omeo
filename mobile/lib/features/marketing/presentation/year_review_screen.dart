import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/marketing/data/marketing_repository.dart';
import 'package:omeo_api/omeo_api.dart' show YearReview;
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/theme/tokens.g.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// Bilan de l'année (`omeo://year-review`) : repas, jours suivis, meilleure
/// série, badges et plats favoris.
class YearReviewScreen extends ConsumerWidget {
  const YearReviewScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final review = ref.watch(yearReviewProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appYearReviewTitle,
              backLabel: l.commonActionBack,
              onBack: onBack,
            ),
            Expanded(
              child: switch (review) {
                AsyncValue(:final value?) => _Content(review: value),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appYearReviewErrorTitle,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(yearReviewProvider),
                ),
                _ => const Center(child: OmeoSpinner()),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.review});

  final YearReview review;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final onCard = text.bodyLarge?.copyWith(color: t.onPrimary);
    final stats = [
      l.appWeeklyMeals(review.meals),
      l.appWeeklyDays(review.daysTracked),
      l.appYearReviewBestStreak(review.bestStreak),
      l.appYearReviewBadges(review.badges),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
      children: [
        OmeoCard(
          variant: OmeoCardVariant.green,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BadgeIcon(
                OmeoIcons.sparkles,
                tone: OmeoTone.glass,
                size: BadgeSize.large,
              ),
              const SizedBox(height: OmeoTokens.space4),
              Semantics(
                header: true,
                child: Text(
                  l.appYearReviewHeadline(review.firstName, '${review.year}'),
                  style: text.headlineMedium?.copyWith(color: t.onPrimary),
                ),
              ),
              const SizedBox(height: OmeoTokens.space3),
              for (final label in stats) Text(label, style: onCard),
            ],
          ),
        ),
        if (review.topDishes.isNotEmpty) ...[
          const SizedBox(height: OmeoTokens.space6),
          Semantics(
            header: true,
            child: Text(l.appYearReviewTopDishes, style: text.titleMedium),
          ),
          const SizedBox(height: OmeoTokens.space2),
          for (final (i, dish) in review.topDishes.indexed)
            OmeoListTile(
              icon: OmeoIcons.utensils,
              iconTone: OmeoTone.accent,
              title: '${i + 1}. $dish',
              showChevron: false,
            ),
        ],
      ],
    );
  }
}

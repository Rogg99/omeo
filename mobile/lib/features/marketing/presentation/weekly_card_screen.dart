import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/marketing/data/marketing_repository.dart';
import 'package:omeo/features/marketing/presentation/survey_card.dart';
import 'package:omeo_api/omeo_api.dart' show WeeklyCard;
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/theme/tokens.g.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// Carte de la semaine : jours suivis, repas, série, plat le plus fréquent.
/// Le sondage de satisfaction s'affiche dessous quand l'API le propose.
class WeeklyCardScreen extends ConsumerWidget {
  const WeeklyCardScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final card = ref.watch(weeklyCardProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appWeeklyTitle,
              backLabel: l.commonActionBack,
              onBack: onBack,
            ),
            Expanded(
              child: switch (card) {
                AsyncValue(:final value?) => _Content(card: value),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appWeeklyErrorTitle,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(weeklyCardProvider),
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

class _Content extends ConsumerWidget {
  const _Content({required this.card});

  final WeeklyCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final surveyDue = ref.watch(surveyDueProvider).value ?? false;
    final onCard = text.bodyMedium?.copyWith(color: t.onPrimary);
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
                OmeoIcons.trophy,
                tone: OmeoTone.glass,
                size: BadgeSize.large,
              ),
              const SizedBox(height: OmeoTokens.space4),
              Semantics(
                header: true,
                child: Text(
                  l.appWeeklyHeadline(card.firstName),
                  style: text.headlineMedium?.copyWith(color: t.onPrimary),
                ),
              ),
              const SizedBox(height: OmeoTokens.space3),
              Text(l.appWeeklyDays(card.daysTracked), style: onCard),
              Text(l.appWeeklyMeals(card.meals), style: onCard),
              Text(l.appWeeklyStreak(card.streak), style: onCard),
              if (card.topDish case final dish? when dish.isNotEmpty)
                Text(l.appWeeklyTopDish(dish), style: onCard),
            ],
          ),
        ),
        if (surveyDue) ...[
          const SizedBox(height: OmeoTokens.space6),
          SurveyCard(onDone: () => ref.invalidate(surveyDueProvider)),
        ],
      ],
    );
  }
}

/// Sondage seul, ouvert par une notification (`omeo://survey`).
class SurveyScreen extends StatelessWidget {
  const SurveyScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appSurveyTitle,
              backLabel: l.commonActionBack,
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                children: [SurveyCard(onDone: onBack)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

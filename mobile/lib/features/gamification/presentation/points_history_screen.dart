import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/formatters.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/gamification/application/gamification_controller.dart';
import 'package:omeo/features/gamification/presentation/rewards_screen.dart'
    show PointEventTile;
import 'package:omeo_api/omeo_api.dart' show PointEvent;

/// Historique des points (REW-04) : toutes les actions, groupées par jour,
/// chargées page par page.
class PointsHistoryScreen extends ConsumerWidget {
  const PointsHistoryScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final history = ref.watch(pointsHistoryProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appRewardsHistoryTitle,
              backLabel: l.commonActionBack,
              onBack: onBack,
            ),
            Expanded(
              child: switch (history) {
                AsyncValue(value: final page?) when page.events.isEmpty =>
                  EmptyState(
                    icon: OmeoIcons.star,
                    title: l.appRewardsHistoryEmpty,
                  ),
                AsyncValue(value: final page?) => ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    for (final (day, events) in _byDay(page.events)) ...[
                      Eyebrow(context.longDate(day)),
                      const SizedBox(height: OmeoTokens.space2),
                      OmeoList(
                        children: [
                          for (final e in events) PointEventTile(event: e),
                        ],
                      ),
                      const SizedBox(height: OmeoTokens.space6),
                    ],
                    if (page.nextCursor != null)
                      OmeoButton(
                        label: l.appRewardsLoadMore,
                        variant: OmeoButtonVariant.outline,
                        onPressed: () => unawaited(
                          ref.read(pointsHistoryProvider.notifier).loadMore(),
                        ),
                      ),
                  ],
                ),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appRewardsErrorTitle,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(pointsHistoryProvider),
                ),
                _ => const Center(child: OmeoSpinner()),
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Regroupement par jour local, pour l'affichage uniquement.
  static List<(DateTime, List<PointEvent>)> _byDay(List<PointEvent> events) {
    final groups = <DateTime, List<PointEvent>>{};
    for (final e in events) {
      final d = e.date.toLocal();
      (groups[DateTime(d.year, d.month, d.day)] ??= []).add(e);
    }
    return [for (final g in groups.entries) (g.key, g.value)];
  }
}

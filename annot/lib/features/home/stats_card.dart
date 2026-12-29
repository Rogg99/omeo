import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo_annot/app/providers.dart';
import 'package:omeo_annot/features/reliability/warning_banner.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/surfaces.dart';

/// Motivation (F11), dans le fuseau du téléphone.
final FutureProvider<AnnotatorStats> statsProvider =
    FutureProvider.autoDispose<AnnotatorStats>(
      (ref) => ref
          .watch(annotRepositoryProvider)
          .stats(tz: ref.watch(deviceTimezoneProvider)),
    );

/// Carte « Ma progression » de l'onglet Moi : objectif du jour, série,
/// impact, plats maîtrisés et à revoir, classement du pays.
class StatsCard extends ConsumerWidget {
  const StatsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider).value;
    if (stats == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final goal = stats.dailyGoal < 1 ? 1 : stats.dailyGoal;
    final board = stats.leaderboard;

    Widget line(OmeoIcons icon, String label) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          OmeoIcon(icon, size: 18, color: t.text2),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: text.bodyMedium)),
        ],
      ),
    );

    return OmeoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.annotStatsTitle, style: text.titleMedium),
          const SizedBox(height: 12),
          Text(
            l10n.annotStatsToday('${stats.todayCount}', '${stats.dailyGoal}'),
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: (stats.todayCount / goal).clamp(0, 1),
            borderRadius: BorderRadius.circular(4),
          ),
          line(OmeoIcons.flame, l10n.annotStatsStreak(stats.streakDays)),
          line(OmeoIcons.check, l10n.annotStatsWeekCorrect(stats.weekCorrect)),
          line(OmeoIcons.sparkles, l10n.annotStatsRules(stats.rulesThisWeek)),
          const SizedBox(height: 16),
          ReliabilityHistory(stats.reliabilityHistory),
          const SizedBox(height: 16),
          Text(l10n.annotStatsBadges, style: text.titleSmall),
          const SizedBox(height: 8),
          if (stats.badges.isEmpty)
            Text(
              l10n.annotStatsNoBadges,
              style: text.bodySmall?.copyWith(color: t.text2),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final badge in stats.badges)
                  OmeoTag(badge.label, icon: OmeoIcons.medal),
              ],
            ),
          if (stats.weakDishes.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(l10n.annotStatsWeak, style: text.titleSmall),
            for (final dish in stats.weakDishes)
              line(
                OmeoIcons.alert,
                l10n.annotStatsWeakItem(dish.label, dish.mistakes),
              ),
          ],
          const SizedBox(height: 16),
          Text(l10n.annotStatsLeaderboard, style: text.titleSmall),
          if (board.rank case final rank?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.annotStatsRank('$rank', '${board.total}'),
                style: text.bodySmall?.copyWith(color: t.text2),
              ),
            ),
          const SizedBox(height: 4),
          for (final row in board.top)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(width: 28, child: Text('${row.rank}.')),
                  Expanded(
                    child: Text(
                      row.me ? '${row.name} (${l10n.annotStatsMe})' : row.name,
                      style: row.me
                          ? text.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            )
                          : text.bodyMedium,
                    ),
                  ),
                  Text(l10n.annotStatsPoints('${row.points}')),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

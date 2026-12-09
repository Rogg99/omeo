import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/formatters.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/gamification/application/gamification_controller.dart';
import 'package:omeo_api/omeo_api.dart'
    show PointEvent, RewardsOverview, UserBadge, UserBadgeStateEnum;

/// Destinations de REW-01, fournies par le routeur.
typedef RewardsNavigation = ({
  VoidCallback onBack,
  VoidCallback onHistory,
  VoidCallback onChallenges,
});

/// Icône d'un badge selon sa famille.
OmeoIcons badgeIcon(String family) => switch (family) {
  'streak' => OmeoIcons.flame,
  'water' => OmeoIcons.drop,
  'meals' => OmeoIcons.camera,
  'content' => OmeoIcons.book,
  'activity' => OmeoIcons.footprints,
  'challenges' => OmeoIcons.trophy,
  'referral' => OmeoIcons.gift,
  _ => OmeoIcons.medal,
};

/// Icône d'un gain de points selon l'action.
OmeoIcons pointIcon(String? action) => switch (action) {
  'meal' => OmeoIcons.camera,
  'feedback' => OmeoIcons.thumbUp,
  'workout' => OmeoIcons.dumbbell,
  'full_day' => OmeoIcons.checklist,
  'calorie_goal' => OmeoIcons.target,
  'water_goal' => OmeoIcons.drop,
  'steps_goal' => OmeoIcons.footprints,
  'weight' => OmeoIcons.scale,
  _ => OmeoIcons.star,
};

/// Mes récompenses (REW-01) : niveau, série, points de la semaine, badges
/// obtenus et à venir, derniers points. Tout est calculé par l'API.
class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({required this.navigation, super.key});

  final RewardsNavigation navigation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rewards = ref.watch(rewardsProvider);
    final points = ref.watch(pointsHistoryProvider).value;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appRewardsTitle,
              backLabel: l.commonActionBack,
              onBack: navigation.onBack,
            ),
            Expanded(
              child: switch (rewards) {
                AsyncValue(value: final r?) => _Content(
                  rewards: r,
                  lastPoints: points?.events.take(3).toList() ?? const [],
                  navigation: navigation,
                ),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appRewardsErrorTitle,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(rewardsProvider),
                ),
                _ => ListView(
                  padding: const EdgeInsets.all(20),
                  children: const [
                    Skeleton(height: 140, radius: OmeoTokens.rLg),
                    SizedBox(height: 12),
                    Skeleton(height: 96, radius: OmeoTokens.rLg),
                  ],
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.rewards,
    required this.lastPoints,
    required this.navigation,
  });

  final RewardsOverview rewards;
  final List<PointEvent> lastPoints;
  final RewardsNavigation navigation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final next = rewards.nextLevel;
    const onBlack = OmeoTokens.cream50;
    final badges = [...rewards.badgesEarned, ...rewards.badgesNext];

    Widget stat(OmeoIcons icon, OmeoTone tone, String value, String label) =>
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: t.surface2,
              borderRadius: BorderRadius.circular(OmeoTokens.rMd),
            ),
            child: Column(
              children: [
                BadgeIcon(icon, tone: tone, size: BadgeSize.small, round: true),
                const SizedBox(height: 6),
                Text(value, style: text.titleMedium),
                Text(
                  label,
                  style: text.labelSmall?.copyWith(color: t.text2),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        OmeoCard(
          variant: OmeoCardVariant.black,
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              OmeoRing(
                size: 92,
                stroke: 8,
                // Dessin de l'anneau à partir du pourcentage renvoyé.
                progress: rewards.progressPercent / 100,
                color: OmeoTokens.orange500,
                trackColor: onBlack.withValues(alpha: 0.12),
                semanticLabel: l.appRewardsLevelSemantics(
                  rewards.level.rank,
                  rewards.level.name,
                ),
                child: Text(
                  context.number(rewards.level.rank),
                  style: text.headlineMedium?.copyWith(color: onBlack),
                ),
              ),
              const SizedBox(width: OmeoTokens.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.appRewardsLevel(rewards.level.rank),
                      style: text.labelSmall?.copyWith(
                        color: onBlack.withValues(alpha: 0.6),
                      ),
                    ),
                    Text(
                      rewards.level.name,
                      style: text.headlineSmall?.copyWith(color: onBlack),
                    ),
                    Text(
                      next == null
                          ? l.appRewardsMaxLevel
                          : l.appRewardsToNext(
                              rewards.pointsToNext,
                              next.name,
                            ),
                      style: text.bodySmall?.copyWith(
                        color: onBlack.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: OmeoTokens.space3),
        Row(
          children: [
            stat(
              OmeoIcons.flame,
              OmeoTone.accent,
              context.number(rewards.streak),
              l.appRewardsStreak,
            ),
            const SizedBox(width: 8),
            stat(
              OmeoIcons.star,
              OmeoTone.primary,
              context.number(rewards.weekPoints),
              l.appRewardsWeekPoints,
            ),
            const SizedBox(width: 8),
            stat(
              OmeoIcons.trophy,
              OmeoTone.warning,
              context.number(rewards.bestStreak),
              l.appRewardsBestStreak,
            ),
          ],
        ),
        const SizedBox(height: OmeoTokens.space6),
        SectionTitle(l.appRewardsBadges),
        const SizedBox(height: OmeoTokens.space3),
        if (badges.isEmpty)
          Text(
            l.appRewardsBadgesEmpty,
            style: text.bodySmall?.copyWith(color: t.text2),
          )
        else
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 8,
            childAspectRatio: 0.72,
            children: [
              for (final b in badges)
                _BadgeTile(badge: b, onTap: () => showBadgeSheet(context, b)),
            ],
          ),
        const SizedBox(height: OmeoTokens.space6),
        SectionTitle(
          l.appRewardsLastPoints,
          actionLabel: l.appRewardsHistory,
          onAction: navigation.onHistory,
        ),
        const SizedBox(height: OmeoTokens.space3),
        if (lastPoints.isNotEmpty)
          OmeoList(
            children: [for (final e in lastPoints) PointEventTile(event: e)],
          ),
        const SizedBox(height: OmeoTokens.space6),
        OmeoListTile(
          icon: OmeoIcons.trophy,
          iconTone: OmeoTone.accent,
          title: l.appChallengesTitle,
          onTap: navigation.onChallenges,
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge, required this.onTap});

  final UserBadge badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final earned = badge.state == UserBadgeStateEnum.earned;
    final locked = badge.state == UserBadgeStateEnum.locked;
    return Semantics(
      button: true,
      label:
          '${badge.badge.name}, ${l.appRewardsBadgeState(badge.state.value)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(OmeoTokens.rMd),
        child: Column(
          children: [
            Opacity(
              opacity: locked ? 0.45 : 1,
              child: BadgeIcon(
                locked ? OmeoIcons.lock : badgeIcon(badge.family),
                tone: earned ? OmeoTone.accent : OmeoTone.neutral,
                size: BadgeSize.large,
                round: true,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              badge.badge.name,
              style: text.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            if (badge.state == UserBadgeStateEnum.inProgress) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: OmeoBar(
                  progress: badge.progressPercent / 100,
                  color: t.accent,
                  thickness: BarThickness.thin,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Détail d'un badge (REW-02) : condition, progression et état.
Future<void> showBadgeSheet(BuildContext context, UserBadge badge) =>
    showOmeoSheet<void>(
      context: context,
      builder: (context) => BadgeSheet(badge: badge),
    );

class BadgeSheet extends StatelessWidget {
  const BadgeSheet({required this.badge, super.key});

  final UserBadge badge;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final earnedAt = badge.earnedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: OmeoTokens.space4),
        Center(
          child: BadgeIcon(
            badgeIcon(badge.family),
            tone: badge.state == UserBadgeStateEnum.earned
                ? OmeoTone.accent
                : OmeoTone.neutral,
            size: BadgeSize.large,
            round: true,
          ),
        ),
        const SizedBox(height: OmeoTokens.space4),
        Center(
          child: OmeoTag(
            l.appRewardsBadgeState(badge.state.value),
            tone: OmeoTone.neutral,
          ),
        ),
        const SizedBox(height: OmeoTokens.space2),
        Semantics(
          header: true,
          child: Text(
            badge.badge.name,
            style: text.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
        if (badge.description != null) ...[
          const SizedBox(height: OmeoTokens.space2),
          Text(
            badge.description!,
            style: text.bodySmall?.copyWith(color: t.text2),
            textAlign: TextAlign.center,
          ),
        ],
        if (badge.state == UserBadgeStateEnum.inProgress) ...[
          const SizedBox(height: OmeoTokens.space5),
          OmeoBar(
            progress: badge.progressPercent / 100,
            color: t.accent,
            thickness: BarThickness.thick,
          ),
          if (badge.progressLabel != null) ...[
            const SizedBox(height: OmeoTokens.space2),
            Text(
              badge.progressLabel!,
              style: text.labelSmall?.copyWith(color: t.text3),
            ),
          ],
        ],
        if (earnedAt != null) ...[
          const SizedBox(height: OmeoTokens.space3),
          Text(
            l.appRewardsEarnedOn(context.longDate(earnedAt.toLocal())),
            style: text.labelSmall?.copyWith(color: t.text3),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: OmeoTokens.space6),
        OmeoButton(
          label: l.appRewardsUnderstood,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// Ligne d'un gain de points.
class PointEventTile extends StatelessWidget {
  const PointEventTile({required this.event, super.key});

  final PointEvent event;

  @override
  Widget build(BuildContext context) {
    final t = context.omeo;
    return OmeoListTile(
      icon: pointIcon(event.action),
      iconTone: OmeoTone.neutral,
      title: event.label,
      subtitle: context.shortDate(event.date.toLocal()),
      showChevron: false,
      trailing: Text(
        context.signedNumber(event.points),
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(color: t.primaryText),
      ),
    );
  }
}

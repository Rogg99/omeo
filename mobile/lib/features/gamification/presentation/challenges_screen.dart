import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/gamification/application/gamification_controller.dart';
import 'package:omeo_api/omeo_api.dart'
    show
        ChallengeSummary,
        ChallengeSummaryValidationEnum,
        Participation,
        ParticipationDaysInnerStatusEnum;

/// Destinations de CHA-01, fournies par le routeur.
typedef ChallengesNavigation = ({
  VoidCallback onBack,
  ValueChanged<Participation> onParticipation,
  ValueChanged<ChallengeSummary> onChallenge,
});

/// Couleur d'un jour de challenge selon son statut.
Color challengeDayColor(
  OmeoThemeTokens t,
  ParticipationDaysInnerStatusEnum s,
) => switch (s) {
  ParticipationDaysInnerStatusEnum.success => t.primary,
  ParticipationDaysInnerStatusEnum.failed => t.danger,
  ParticipationDaysInnerStatusEnum.pending => t.accent,
  ParticipationDaysInnerStatusEnum.upcoming => t.surface2,
};

/// Challenges (CHA-01) : actifs en tête avec la règle du jour, puis le
/// catalogue.
class ChallengesScreen extends ConsumerWidget {
  const ChallengesScreen({required this.navigation, super.key});

  final ChallengesNavigation navigation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final active = ref.watch(activeChallengesProvider);
    final catalog = ref.watch(challengesProvider);

    void retry() => ref
      ..invalidate(activeChallengesProvider)
      ..invalidate(challengesProvider);

    final error = active.error ?? catalog.error;
    final mine = active.value;
    final all = catalog.value;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appChallengesTitle,
              backLabel: l.commonActionBack,
              onBack: navigation.onBack,
            ),
            Expanded(
              child: switch ((mine, all)) {
                (final mine?, final all?) => ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    if (mine.isNotEmpty) ...[
                      Eyebrow(l.appChallengesActive),
                      const SizedBox(height: OmeoTokens.space2),
                      for (final p in mine) ...[
                        ActiveChallengeCard(
                          participation: p,
                          onTap: () => navigation.onParticipation(p),
                        ),
                        const SizedBox(height: OmeoTokens.space3),
                      ],
                      const SizedBox(height: OmeoTokens.space3),
                    ],
                    Eyebrow(l.appChallengesDiscover),
                    const SizedBox(height: OmeoTokens.space2),
                    if (all.every((c) => c.joined ?? false))
                      EmptyState(
                        icon: OmeoIcons.trophy,
                        title: l.appChallengesEmpty,
                      ),
                    for (final c in all)
                      if (!(c.joined ?? false)) ...[
                        _CatalogRow(
                          challenge: c,
                          onTap: () => navigation.onChallenge(c),
                        ),
                        const SizedBox(height: 10),
                      ],
                  ],
                ),
                _ when error != null => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appChallengesErrorTitle,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: retry,
                ),
                _ => ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      const Skeleton(height: 72, radius: OmeoTokens.rLg),
                      const SizedBox(height: 10),
                    ],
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

/// Icône d'un challenge selon sa validation.
OmeoIcons challengeIcon(ChallengeSummary c) =>
    c.validation == ChallengeSummaryValidationEnum.manual
    ? OmeoIcons.ban
    : OmeoIcons.bolt;

/// Carte d'un challenge en cours : jour, série, état du jour.
class ActiveChallengeCard extends StatelessWidget {
  const ActiveChallengeCard({
    required this.participation,
    required this.onTap,
    super.key,
  });

  final Participation participation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final today = participation.today;
    final progress = today?.todayProgress;
    return OmeoCard(
      onTap: onTap,
      semanticLabel: participation.challenge.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BadgeIcon(
                challengeIcon(participation.challenge),
                tone: OmeoTone.info,
                size: BadgeSize.large,
              ),
              const SizedBox(width: OmeoTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(participation.challenge.name, style: text.titleMedium),
                    Text(
                      [
                        if (today != null)
                          l.appChallengesDayOf(
                            today.dayIndex,
                            today.durationDays,
                          ),
                        l.appChallengesStreak(participation.streak),
                      ].join(' · '),
                      style: text.labelSmall?.copyWith(color: t.text3),
                    ),
                  ],
                ),
              ),
              if (progress != null)
                OmeoRing(
                  size: 52,
                  stroke: 6,
                  // Dessin de l'anneau à partir de la progression renvoyée.
                  progress: progress.toDouble(),
                  color: t.info,
                  trackColor: t.infoSoft,
                  semanticLabel: today?.todayLabel ?? '',
                ),
            ],
          ),
          const SizedBox(height: OmeoTokens.space3),
          Row(
            children: [
              for (final (i, d) in participation.days.indexed) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: challengeDayColor(t, d.status),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CatalogRow extends StatelessWidget {
  const _CatalogRow({required this.challenge, required this.onTap});

  final ChallengeSummary challenge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return OmeoCard.tight(
      onTap: onTap,
      semanticLabel: challenge.name,
      child: Row(
        children: [
          BadgeIcon(challengeIcon(challenge), tone: OmeoTone.accent),
          const SizedBox(width: OmeoTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(challenge.name, style: text.titleSmall),
                Text(
                  l.appChallengesMeta(
                    challenge.durationDays,
                    challenge.ruleLabel,
                  ),
                  style: text.labelSmall?.copyWith(color: t.text3),
                ),
              ],
            ),
          ),
          OmeoIcon(OmeoIcons.chevR, color: t.text3, mirrorInRtl: true),
        ],
      ),
    );
  }
}

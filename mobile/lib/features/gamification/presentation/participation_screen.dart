import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/formatters.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/gamification/application/gamification_controller.dart';
import 'package:omeo/features/gamification/presentation/challenge_screen.dart'
    show ChallengeRewardCard;
import 'package:omeo/features/gamification/presentation/challenges_screen.dart'
    show challengeDayColor, challengeIcon;
import 'package:omeo_api/omeo_api.dart'
    show
        ChallengeSummaryValidationEnum,
        LevelInfo,
        Participation,
        ParticipationDaysInnerStatusEnum,
        ParticipationStatusEnum;
import 'package:share_plus/share_plus.dart';

/// Destinations d'une participation, fournies par le routeur.
typedef ParticipationNavigation = ({
  VoidCallback onBack,

  /// Challenge abandonné.
  VoidCallback onLeft,

  /// Tous les challenges (CHA-01).
  VoidCallback onAll,

  /// Niveau atteint grâce à la journée validée (REW-03).
  ValueChanged<LevelInfo> onLevelUp,
});

/// Un challenge suivi : état du jour, calendrier, série et taux (CHA-02),
/// validation manuelle (CHA-03), puis réussite (CHA-04).
class ParticipationScreen extends ConsumerStatefulWidget {
  const ParticipationScreen({
    required this.participationId,
    required this.navigation,
    super.key,
  });

  final String participationId;
  final ParticipationNavigation navigation;

  @override
  ConsumerState<ParticipationScreen> createState() =>
      _ParticipationScreenState();
}

class _ParticipationScreenState extends ConsumerState<ParticipationScreen> {
  bool _busy = false;

  Future<void> _check({required bool done}) async {
    setState(() => _busy = true);
    unawaited(HapticFeedback.mediumImpact());
    try {
      final now = DateTime.now();
      final rewards = await ref
          .read(challengeActionsProvider)
          .checkDay(
            widget.participationId,
            date: DateTime(now.year, now.month, now.day),
            done: done,
          );
      final level = rewards.levelUp;
      if (level != null && mounted) widget.navigation.onLevelUp(level);
    } on ApiFailure {
      // Déjà présenté par le bus global d'erreurs.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _leave() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showOmeoSheet<bool>(
      context: context,
      title: l.appChallengesLeaveTitle,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.appChallengesLeaveBody,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: context.omeo.text2),
          ),
          const SizedBox(height: OmeoTokens.space5),
          OmeoButton(
            label: l.appChallengesLeaveConfirm,
            variant: OmeoButtonVariant.danger,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: OmeoTokens.space1),
          OmeoButton(
            label: l.commonActionCancel,
            variant: OmeoButtonVariant.ghost,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(challengeActionsProvider).leave(widget.participationId);
      if (mounted) widget.navigation.onLeft();
    } on ApiFailure {
      // Déjà présenté par le bus global d'erreurs.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final participation = ref.watch(
      participationProvider(widget.participationId),
    );
    final value = participation.value;
    if (value != null && value.status == ParticipationStatusEnum.succeeded) {
      return ChallengeSuccessView(
        participation: value,
        onContinue: widget.navigation.onBack,
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: value?.challenge.name ?? '',
              eyebrow: l.appChallengesTitle,
              backLabel: l.commonActionBack,
              onBack: widget.navigation.onBack,
              trailing: OmeoIconButton(
                icon: OmeoIcons.trophy,
                semanticLabel: l.appChallengesTitle,
                onPressed: widget.navigation.onAll,
              ),
            ),
            Expanded(
              child: switch (participation) {
                AsyncValue(value: final p?)
                    when p.status != ParticipationStatusEnum.active =>
                  EmptyState(
                    icon: OmeoIcons.flag,
                    title: l.appChallengesFailedTitle,
                    message: l.appChallengesFailedBody,
                    actionLabel: l.appChallengesTitle,
                    onAction: widget.navigation.onAll,
                  ),
                AsyncValue(value: final p?) => _Content(
                  participation: p,
                  busy: _busy,
                  onCheck: (done) => unawaited(_check(done: done)),
                  onLeave: () => unawaited(_leave()),
                ),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appChallengesDetailError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(
                    participationProvider(widget.participationId),
                  ),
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
  const _Content({
    required this.participation,
    required this.busy,
    required this.onCheck,
    required this.onLeave,
  });

  final Participation participation;
  final bool busy;
  final ValueChanged<bool> onCheck;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final challenge = participation.challenge;
    final today = participation.today;
    final auto = challenge.validation == ChallengeSummaryValidationEnum.auto;
    final threshold = challenge.successThresholdPercent;

    Widget stat(String value, String label) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: t.surface2,
          borderRadius: BorderRadius.circular(OmeoTokens.rMd),
        ),
        child: Column(
          children: [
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
        if (today != null && (today.canCheck ?? false))
          _ManualCheck(
            question: challenge.ruleLabel,
            icon: challengeIcon(challenge),
            dayLabel: l.appChallengesDayOf(today.dayIndex, today.durationDays),
            busy: busy,
            onCheck: onCheck,
          )
        else if (today != null)
          OmeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.appChallengesToday,
                            style: text.labelSmall?.copyWith(color: t.text2),
                          ),
                          Text(
                            today.todayLabel ??
                                l.appChallengesDayStatus(
                                  today.todayStatus.value,
                                ),
                            style: text.titleMedium,
                          ),
                        ],
                      ),
                    ),
                    if (today.todayProgress != null)
                      OmeoRing(
                        size: 76,
                        stroke: 8,
                        // Dessin de l'anneau à partir de la valeur renvoyée.
                        progress: today.todayProgress!.toDouble(),
                        color: t.info,
                        trackColor: t.infoSoft,
                        semanticLabel: today.todayLabel ?? '',
                      ),
                  ],
                ),
                if (auto) ...[
                  const SizedBox(height: OmeoTokens.space3),
                  OmeoBanner(
                    icon: OmeoIcons.sparkles,
                    tone: OmeoTone.info,
                    child: Text(l.appChallengesAutoBanner),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: OmeoTokens.space3),
        Row(
          children: [
            stat(
              context.number(participation.streak),
              l.appChallengesStreakLabel,
            ),
            const SizedBox(width: 8),
            stat(
              l.appChallengesPercent(participation.successRatePercent),
              l.appChallengesSuccessRate,
            ),
            if (threshold != null) ...[
              const SizedBox(width: 8),
              stat(l.appChallengesPercent(threshold), l.appChallengesThreshold),
            ],
          ],
        ),
        const SizedBox(height: OmeoTokens.space3),
        OmeoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.appChallengesCalendar(participation.days.length),
                style: text.titleSmall,
              ),
              const SizedBox(height: OmeoTokens.space3),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (i, d) in participation.days.indexed)
                    Semantics(
                      label: l.appChallengesDaySemantics(
                        i + 1,
                        l.appChallengesDayStatus(d.status.value),
                      ),
                      excludeSemantics: true,
                      child: Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: challengeDayColor(t, d.status),
                          borderRadius: BorderRadius.circular(OmeoTokens.rXs),
                        ),
                        child: Text(
                          context.number(i + 1),
                          style: text.labelSmall?.copyWith(
                            color:
                                d.status ==
                                    ParticipationDaysInnerStatusEnum.upcoming
                                ? t.text2
                                : t.textInv,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        ChallengeRewardCard(challenge: challenge),
        const SizedBox(height: OmeoTokens.space4),
        OmeoButton(
          label: l.appChallengesLeave,
          variant: OmeoButtonVariant.outline,
          size: OmeoButtonSize.medium,
          onPressed: busy ? null : onLeave,
        ),
      ],
    );
  }
}

/// CHA-03 : l'utilisateur coche sa journée, en un geste.
class _ManualCheck extends StatelessWidget {
  const _ManualCheck({
    required this.question,
    required this.icon,
    required this.dayLabel,
    required this.busy,
    required this.onCheck,
  });

  final String question;
  final OmeoIcons icon;
  final String dayLabel;
  final bool busy;
  final ValueChanged<bool> onCheck;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return OmeoCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          BadgeIcon(
            icon,
            tone: OmeoTone.danger,
            size: BadgeSize.large,
            round: true,
          ),
          const SizedBox(height: OmeoTokens.space3),
          Text(dayLabel, style: text.labelSmall?.copyWith(color: t.text3)),
          const SizedBox(height: OmeoTokens.space1),
          Semantics(
            header: true,
            child: Text(
              l.appChallengesCheckQuestion,
              style: text.headlineSmall,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: OmeoTokens.space1),
          Text(
            question,
            style: text.bodySmall?.copyWith(color: t.text2),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: OmeoTokens.space5),
          OmeoButton(
            label: l.appChallengesCheckYes,
            icon: OmeoIcons.check,
            loading: busy,
            onPressed: busy ? null : () => onCheck(true),
          ),
          const SizedBox(height: OmeoTokens.space2),
          OmeoButton(
            label: l.appChallengesCheckNo,
            variant: OmeoButtonVariant.outline,
            onPressed: busy ? null : () => onCheck(false),
          ),
        ],
      ),
    );
  }
}

/// CHA-04 : moment de fierté, badge, points et partage facultatif.
class ChallengeSuccessView extends StatelessWidget {
  const ChallengeSuccessView({
    required this.participation,
    required this.onContinue,
    super.key,
  });

  final Participation participation;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final challenge = participation.challenge;
    const onGreen = OmeoTokens.cream50;
    return Scaffold(
      backgroundColor: OmeoTokens.sage800,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 72, 20, 24),
          children: [
            Center(
              child: Container(
                width: 170,
                height: 170,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: Alignment(-0.4, -0.4),
                    colors: [OmeoTokens.orange500, OmeoTokens.orange600],
                  ),
                ),
                child: Center(
                  child: OmeoIcon(
                    challengeIcon(challenge),
                    size: 72,
                    color: onGreen,
                  ),
                ),
              ),
            ),
            const SizedBox(height: OmeoTokens.space6),
            Semantics(
              header: true,
              child: Text(
                l.appChallengesSuccessTitle,
                style: text.headlineLarge?.copyWith(color: onGreen),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: OmeoTokens.space2),
            Text(
              [
                challenge.name,
                l.appChallengesSuccessRateLine(
                  participation.successRatePercent,
                ),
              ].join(' · '),
              style: text.bodyMedium?.copyWith(
                color: onGreen.withValues(alpha: 0.75),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: OmeoTokens.space5),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                if (challenge.badge != null)
                  OmeoTag(
                    l.appChallengesRewardBadge(challenge.badge!.name),
                    tone: OmeoTone.glass,
                    icon: OmeoIcons.medal,
                  ),
                if (challenge.points != null)
                  OmeoTag(
                    l.appChallengesRewardPoints(challenge.points!),
                    tone: OmeoTone.glass,
                  ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OmeoButton(
              label: l.appChallengesContinue,
              variant: OmeoButtonVariant.white,
              onPressed: onContinue,
            ),
            const SizedBox(height: OmeoTokens.space2),
            OmeoButton(
              label: l.appChallengesShare,
              icon: OmeoIcons.share,
              variant: OmeoButtonVariant.ghost,
              onPressed: () => unawaited(
                SharePlus.instance.share(
                  ShareParams(
                    text: l.appChallengesShareMessage(challenge.name),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

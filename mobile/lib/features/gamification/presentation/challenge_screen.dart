import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/gamification/application/gamification_controller.dart';
import 'package:omeo/features/gamification/presentation/challenges_screen.dart'
    show challengeIcon;
import 'package:omeo_api/omeo_api.dart'
    show ChallengeSummary, ChallengeSummaryValidationEnum, Participation;

/// Destinations du détail d'un challenge du catalogue.
typedef ChallengeNavigation = ({
  VoidCallback onBack,

  /// Challenge rejoint : ouvre la participation.
  ValueChanged<Participation> onJoined,

  /// Présentation d'Omeo Plus (limite Free).
  VoidCallback onPlus,
});

/// Détail d'un challenge à relever : règle, durée, seuil, récompense.
/// En Free, rejoindre un 2e challenge propose de remplacer l'actuel ou de
/// passer à Plus (CHA-05).
class ChallengeScreen extends ConsumerStatefulWidget {
  const ChallengeScreen({
    required this.challengeId,
    required this.navigation,
    super.key,
  });

  final String challengeId;
  final ChallengeNavigation navigation;

  @override
  ConsumerState<ChallengeScreen> createState() => _ChallengeScreenState();
}

/// Choix de la feuille « Un challenge à la fois ».
enum _LimitChoice { plus, replace }

class _ChallengeScreenState extends ConsumerState<ChallengeScreen> {
  bool _joining = false;

  Future<void> _join() async {
    setState(() => _joining = true);
    final actions = ref.read(challengeActionsProvider);
    try {
      final p = await actions.join(widget.challengeId);
      if (mounted) widget.navigation.onJoined(p);
    } on ApiFailure catch (e) {
      if (isChallengeLimit(e) && mounted) await _limit();
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  Future<void> _limit() async {
    final l = AppLocalizations.of(context);
    final current = (await ref.read(
      activeChallengesProvider.future,
    )).firstOrNull;
    if (!mounted) return;
    final choice = await showOmeoSheet<_LimitChoice>(
      context: context,
      title: l.appChallengesLimitTitle,
      builder: (context) => ChallengeLimitSheet(
        current: current,
        onPlus: () => Navigator.of(context).pop(_LimitChoice.plus),
        onReplace: current == null
            ? null
            : () => Navigator.of(context).pop(_LimitChoice.replace),
        onCancel: () => Navigator.of(context).pop(),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _LimitChoice.plus:
        widget.navigation.onPlus();
      case _LimitChoice.replace when current != null:
        try {
          final p = await ref
              .read(challengeActionsProvider)
              .replace(current: current.id, challengeId: widget.challengeId);
          if (mounted) widget.navigation.onJoined(p);
        } on ApiFailure {
          // Déjà présenté par le bus global d'erreurs.
        }
      case _LimitChoice.replace || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final challenge = ref.watch(challengeProvider(widget.challengeId));
    final value = challenge.value;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: value?.name ?? '',
              eyebrow: l.appChallengesTitle,
              backLabel: l.commonActionBack,
              onBack: widget.navigation.onBack,
            ),
            Expanded(
              child: switch (challenge) {
                AsyncValue(value: final c?) => _Content(challenge: c),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appChallengesDetailError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () =>
                      ref.invalidate(challengeProvider(widget.challengeId)),
                ),
                _ => const Center(child: OmeoSpinner()),
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: value == null || (value.joined ?? false)
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: OmeoButton(
                label: l.appChallengesJoin,
                loading: _joining,
                onPressed: _joining ? null : () => unawaited(_join()),
              ),
            ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.challenge});

  final ChallengeSummary challenge;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final threshold = challenge.successThresholdPercent;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Center(
          child: BadgeIcon(
            challengeIcon(challenge),
            tone: OmeoTone.accent,
            size: BadgeSize.large,
            round: true,
          ),
        ),
        const SizedBox(height: OmeoTokens.space4),
        Text(
          l.appChallengesMeta(challenge.durationDays, challenge.ruleLabel),
          style: text.titleMedium,
          textAlign: TextAlign.center,
        ),
        if (challenge.description != null) ...[
          const SizedBox(height: OmeoTokens.space2),
          Text(
            challenge.description!,
            style: text.bodySmall?.copyWith(color: t.text2),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: OmeoTokens.space4),
        OmeoBanner(
          icon: challenge.validation == ChallengeSummaryValidationEnum.auto
              ? OmeoIcons.sparkles
              : OmeoIcons.check,
          tone: OmeoTone.info,
          child: Text(
            challenge.validation == ChallengeSummaryValidationEnum.auto
                ? l.appChallengesAutoBanner
                : l.appChallengesCheckQuestion,
          ),
        ),
        if (threshold != null) ...[
          const SizedBox(height: OmeoTokens.space3),
          OmeoListTile(
            icon: OmeoIcons.target,
            title: l.appChallengesPercent(threshold),
            subtitle: l.appChallengesThreshold,
            showChevron: false,
          ),
        ],
        ChallengeRewardCard(challenge: challenge),
      ],
    );
  }
}

/// « À la clé » : badge et points renvoyés par l'API.
class ChallengeRewardCard extends StatelessWidget {
  const ChallengeRewardCard({required this.challenge, super.key});

  final ChallengeSummary challenge;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final badge = challenge.badge;
    final points = challenge.points;
    if (badge == null && points == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: OmeoTokens.space3),
      child: OmeoCard(
        child: Row(
          children: [
            const BadgeIcon(OmeoIcons.gift, tone: OmeoTone.accent),
            const SizedBox(width: OmeoTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.appChallengesRewardTitle, style: text.titleSmall),
                  Text(
                    [
                      if (badge != null) l.appChallengesRewardBadge(badge.name),
                      if (points != null) l.appChallengesRewardPoints(points),
                    ].join(' · '),
                    style: text.labelSmall?.copyWith(color: t.text3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// CHA-05 : limite Free, choix entre Plus et remplacer l'actuel.
class ChallengeLimitSheet extends StatelessWidget {
  const ChallengeLimitSheet({
    required this.current,
    required this.onPlus,
    required this.onReplace,
    required this.onCancel,
    super.key,
  });

  final Participation? current;
  final VoidCallback onPlus;
  final VoidCallback? onReplace;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final today = current?.today;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (current != null && today != null)
          Text(
            l.appChallengesLimitBody(
              current!.challenge.name,
              today.dayIndex,
              today.durationDays,
            ),
            style: text.bodySmall?.copyWith(color: t.text2),
          ),
        const SizedBox(height: OmeoTokens.space4),
        OmeoCard(
          variant: OmeoCardVariant.black,
          child: Row(
            children: [
              const BadgeIcon(OmeoIcons.crown, tone: OmeoTone.glass),
              const SizedBox(width: OmeoTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.appChallengesLimitPlus,
                      style: text.titleSmall?.copyWith(
                        color: OmeoTokens.cream50,
                      ),
                    ),
                    Text(
                      l.appChallengesLimitPlusSub,
                      style: text.labelSmall?.copyWith(
                        color: OmeoTokens.cream50.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              OmeoButton(
                label: l.appChallengesLimitTry,
                variant: OmeoButtonVariant.white,
                size: OmeoButtonSize.small,
                expand: false,
                onPressed: onPlus,
              ),
            ],
          ),
        ),
        if (onReplace != null) ...[
          const SizedBox(height: OmeoTokens.space3),
          OmeoButton(
            label: l.appChallengesLimitReplace,
            variant: OmeoButtonVariant.outline,
            onPressed: onReplace,
          ),
        ],
        const SizedBox(height: OmeoTokens.space1),
        OmeoButton(
          label: l.commonActionCancel,
          variant: OmeoButtonVariant.ghost,
          onPressed: onCancel,
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/formatters.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/content/presentation/remote_image.dart';
import 'package:omeo/features/programs/application/programs_controller.dart';
import 'package:omeo_api/omeo_api.dart' show Enrollment, ProgramDetail;

/// Destinations de PRG-02, fournies par le routeur.
typedef ProgramNavigation = ({
  VoidCallback onBack,

  /// Programme commencé, ou déjà en cours : ouvre « ma journée ».
  VoidCallback onStarted,

  /// Programme réservé à Plus.
  VoidCallback onLocked,
});

/// Fiche programme (PRG-02) : promesse, contenu, récompense. Remplacer un
/// programme en cours demande une confirmation explicite (PRG-05).
class ProgramScreen extends ConsumerStatefulWidget {
  const ProgramScreen({
    required this.programId,
    required this.navigation,
    super.key,
  });

  final String programId;
  final ProgramNavigation navigation;

  @override
  ConsumerState<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends ConsumerState<ProgramScreen> {
  bool _starting = false;

  Future<void> _start(ProgramDetail program) async {
    if (program.locked) return widget.navigation.onLocked();
    if (program.isActive ?? false) return widget.navigation.onStarted();
    final active = await ref.read(activeProgramProvider(null).future);
    if (!mounted) return;
    var replace = false;
    if (active != null) {
      replace = await _confirmReplace(active, program) ?? false;
      if (!replace) return;
    }
    await _enroll(program, replace: replace);
  }

  Future<void> _enroll(ProgramDetail program, {required bool replace}) async {
    setState(() => _starting = true);
    try {
      await ref
          .read(programActionsProvider)
          .enroll(program.id, replace: replace);
      if (mounted) widget.navigation.onStarted();
    } on ProblemFailure catch (e) {
      // Un autre programme est devenu actif entre-temps.
      if (e.status == 409 && mounted) {
        final active = await ref.read(activeProgramProvider(null).future);
        if (active != null && mounted) {
          final confirmed = await _confirmReplace(active, program) ?? false;
          if (confirmed) await _enroll(program, replace: true);
        }
      }
    } on ApiFailure {
      // Déjà présenté par le bus global d'erreurs.
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<bool?> _confirmReplace(Enrollment active, ProgramDetail next) {
    final l = AppLocalizations.of(context);
    return showOmeoSheet<bool>(
      context: context,
      builder: (context) => ReplaceProgramSheet(
        current: active,
        nextName: next.name,
        onConfirm: () => Navigator.of(context).pop(true),
        onKeep: () => Navigator.of(context).pop(false),
      ),
      title: l.appProgramsReplaceTitle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final program = ref.watch(programProvider(widget.programId));
    final value = program.value;
    return Scaffold(
      body: switch (program) {
        AsyncValue(value: final p?) => _Content(
          program: p,
          onBack: widget.navigation.onBack,
        ),
        AsyncValue(:final error?) => SafeArea(
          child: Column(
            children: [
              OmeoTopBar(
                title: '',
                backLabel: l.commonActionBack,
                onBack: widget.navigation.onBack,
              ),
              Expanded(
                child: EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appProgramsDetailError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () =>
                      ref.invalidate(programProvider(widget.programId)),
                ),
              ),
            ],
          ),
        ),
        _ => const Center(child: OmeoSpinner()),
      },
      bottomNavigationBar: value == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: OmeoButton(
                label: (value.isActive ?? false)
                    ? l.appProgramsSeeDay
                    : l.appProgramsStart,
                icon: value.locked ? OmeoIcons.lock : null,
                loading: _starting,
                onPressed: _starting ? null : () => unawaited(_start(value)),
              ),
            ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.program, required this.onBack});

  final ProgramDetail program;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final rewards = program.rewards;
    final preview = program.daysPreview ?? const [];

    Widget stat(String value, String label) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: t.surface2,
          borderRadius: BorderRadius.circular(OmeoTokens.rMd),
        ),
        child: Column(
          children: [
            Text(value, style: text.titleMedium, textAlign: TextAlign.center),
            Text(
              label,
              style: text.labelSmall?.copyWith(color: t.text2),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              RemoteImage(program.cover, height: 260),
              PositionedDirectional(
                top: MediaQuery.paddingOf(context).top + 12,
                start: 16,
                child: OmeoIconButton(
                  icon: OmeoIcons.chevL,
                  semanticLabel: l.commonActionBack,
                  mirrorInRtl: true,
                  onPressed: onBack,
                ),
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          sliver: SliverList.list(
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OmeoTag(l.appProgramsGoal(program.goal.value)),
                  if (program.isActive ?? false)
                    OmeoTag(l.appProgramsActiveTag, tone: OmeoTone.accent),
                  if (program.locked) OmeoTag.plus(l.appHomePlusTag),
                ],
              ),
              const SizedBox(height: OmeoTokens.space2),
              Semantics(
                header: true,
                child: Text(program.name, style: text.headlineMedium),
              ),
              if (program.description != null) ...[
                const SizedBox(height: OmeoTokens.space2),
                Text(
                  program.description!,
                  style: text.bodySmall?.copyWith(color: t.text2),
                ),
              ],
              const SizedBox(height: OmeoTokens.space4),
              Row(
                children: [
                  stat(
                    context.number(program.weeks),
                    l.appProgramsWeeksLabel(program.weeks),
                  ),
                  if (rewards?.points != null) ...[
                    const SizedBox(width: 8),
                    stat(
                      context.signedNumber(rewards!.points!),
                      l.appChallengesRewardTitle,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: OmeoTokens.space6),
              SectionTitle(l.appProgramsEachDay),
              const SizedBox(height: OmeoTokens.space3),
              OmeoList(
                children: [
                  for (final (icon, title, sub) in [
                    (
                      OmeoIcons.utensils,
                      l.appProgramsDailyMeals,
                      l.appProgramsDailyMealsSub,
                    ),
                    (
                      OmeoIcons.dumbbell,
                      l.appProgramsDailyWorkout,
                      l.appProgramsDailyWorkoutSub,
                    ),
                    (
                      OmeoIcons.lightbulb,
                      l.appProgramsDailyTip,
                      l.appProgramsDailyTipSub,
                    ),
                    (
                      OmeoIcons.checklist,
                      l.appProgramsDailyTasks,
                      l.appProgramsDailyTasksSub,
                    ),
                  ])
                    OmeoListTile(
                      icon: icon,
                      title: title,
                      subtitle: sub,
                      showChevron: false,
                    ),
                ],
              ),
              if (preview.isNotEmpty) ...[
                const SizedBox(height: OmeoTokens.space6),
                SectionTitle(l.appProgramsPreviewTitle),
                const SizedBox(height: OmeoTokens.space3),
                OmeoList(
                  children: [
                    for (final d in preview)
                      OmeoListTile(
                        title: l.appProgramsPreviewDay(d.dayIndex),
                        subtitle: d.tasks.map((t) => t.label).join(' · '),
                        showChevron: false,
                      ),
                  ],
                ),
              ],
              if (rewards?.badge != null) ...[
                const SizedBox(height: OmeoTokens.space4),
                OmeoCard(
                  child: Row(
                    children: [
                      const BadgeIcon(OmeoIcons.medal, tone: OmeoTone.accent),
                      const SizedBox(width: OmeoTokens.space3),
                      Expanded(
                        child: Text(
                          l.appProgramsBadgeReward(rewards!.badge!.name),
                          style: text.titleSmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: OmeoTokens.space3),
              Text(
                l.appProgramsDisclaimer,
                style: text.labelSmall?.copyWith(color: t.text3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// PRG-05 : un seul programme actif, confirmation avant de le remplacer.
class ReplaceProgramSheet extends StatelessWidget {
  const ReplaceProgramSheet({
    required this.current,
    required this.nextName,
    required this.onConfirm,
    required this.onKeep,
    super.key,
  });

  final Enrollment current;
  final String nextName;
  final VoidCallback onConfirm;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.appProgramsReplaceBody(current.program.name, current.percent),
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: context.omeo.text2),
        ),
        const SizedBox(height: OmeoTokens.space5),
        OmeoButton(
          label: l.appProgramsReplaceConfirm(nextName),
          onPressed: onConfirm,
        ),
        const SizedBox(height: OmeoTokens.space1),
        OmeoButton(
          label: l.appProgramsReplaceKeep,
          variant: OmeoButtonVariant.ghost,
          onPressed: onKeep,
        ),
      ],
    );
  }
}

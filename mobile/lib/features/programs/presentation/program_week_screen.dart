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
import 'package:omeo/features/programs/application/programs_controller.dart';
import 'package:omeo/features/programs/presentation/program_day_screen.dart'
    show dayStatusStyle;
import 'package:omeo_api/omeo_api.dart'
    show Enrollment, ProgramDayViewStatusEnum;

/// Destinations de PRG-04, fournies par le routeur.
typedef ProgramWeekNavigation = ({
  VoidCallback onBack,
  ValueChanged<DateTime> onDay,

  /// Programme arrêté.
  VoidCallback onQuit,
});

/// Programme · semaine (PRG-04) : avancement, jours manqués visibles mais
/// non bloquants, et arrêt du programme.
class ProgramWeekScreen extends ConsumerStatefulWidget {
  const ProgramWeekScreen({required this.navigation, super.key});

  final ProgramWeekNavigation navigation;

  @override
  ConsumerState<ProgramWeekScreen> createState() => _ProgramWeekScreenState();
}

class _ProgramWeekScreenState extends ConsumerState<ProgramWeekScreen> {
  bool _quitting = false;

  Future<void> _quit() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showOmeoSheet<bool>(
      context: context,
      title: l.appProgramsQuitTitle,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.appProgramsQuitBody,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: context.omeo.text2),
          ),
          const SizedBox(height: OmeoTokens.space5),
          OmeoButton(
            label: l.appProgramsQuitConfirm,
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
    setState(() => _quitting = true);
    try {
      await ref.read(programActionsProvider).quit();
      if (mounted) widget.navigation.onQuit();
    } on ApiFailure {
      // Déjà présenté par le bus global d'erreurs.
    } finally {
      if (mounted) setState(() => _quitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final enrollment = ref.watch(activeProgramProvider(null));
    final value = enrollment.value;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: value?.program.name ?? l.appProgramsTitle,
              eyebrow: l.appProgramsWeekTitle,
              backLabel: l.commonActionBack,
              onBack: widget.navigation.onBack,
            ),
            Expanded(
              child: switch (enrollment) {
                AsyncValue(hasValue: true) when value == null => EmptyState(
                  icon: OmeoIcons.flag,
                  title: l.appProgramsNoneTitle,
                  message: l.appProgramsNoneBody,
                ),
                AsyncValue(hasValue: true) => _Week(
                  enrollment: value!,
                  onDay: widget.navigation.onDay,
                  quitting: _quitting,
                  onQuit: () => unawaited(_quit()),
                ),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appProgramsDayError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(activeProgramProvider(null)),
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

class _Week extends StatelessWidget {
  const _Week({
    required this.enrollment,
    required this.onDay,
    required this.quitting,
    required this.onQuit,
  });

  final Enrollment enrollment;
  final ValueChanged<DateTime> onDay;
  final bool quitting;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        OmeoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(l.appProgramsProgress, style: text.titleSmall),
                  ),
                  Text(
                    l.appProgramsPercent(enrollment.percent),
                    style: text.titleSmall,
                  ),
                ],
              ),
              const SizedBox(height: OmeoTokens.space2),
              // Dessin de la barre à partir du pourcentage renvoyé.
              OmeoBar(progress: enrollment.percent / 100),
            ],
          ),
        ),
        const SizedBox(height: OmeoTokens.space4),
        for (final d in enrollment.week) ...[
          Builder(
            builder: (context) {
              final (icon, tone) = dayStatusStyle(d.status);
              final upcoming =
                  d.status == ProgramDayViewStatusEnum.upcoming ||
                  d.status == null;
              return OmeoCard.tight(
                onTap: upcoming ? null : () => onDay(d.date),
                child: Row(
                  children: [
                    BadgeIcon(icon, tone: tone, size: BadgeSize.small),
                    const SizedBox(width: OmeoTokens.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.shortDate(d.date),
                            style: text.titleSmall,
                          ),
                          Text(
                            l.appProgramsDayStatus(d.status?.value ?? ''),
                            style: text.labelSmall?.copyWith(color: t.text3),
                          ),
                        ],
                      ),
                    ),
                    if (!upcoming)
                      OmeoIcon(
                        OmeoIcons.chevR,
                        color: t.text3,
                        mirrorInRtl: true,
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: OmeoTokens.space4),
        OmeoButton(
          label: l.appProgramsQuit,
          variant: OmeoButtonVariant.outline,
          loading: quitting,
          onPressed: quitting ? null : onQuit,
        ),
      ],
    );
  }
}

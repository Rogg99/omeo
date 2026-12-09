import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/content/presentation/remote_image.dart';
import 'package:omeo/features/programs/application/programs_controller.dart';
import 'package:omeo_api/omeo_api.dart' show Enrollment, Goal, ProgramSummary;

/// Destinations de PRG-01, fournies par le routeur.
typedef ProgramsNavigation = ({
  VoidCallback onBack,
  ValueChanged<ProgramSummary> onProgram,

  /// « Voir ma journée » du programme en cours.
  VoidCallback onActive,
});

/// Programmes (PRG-01) : le programme actif en tête, puis le catalogue
/// filtré par objectif.
class ProgramsScreen extends ConsumerStatefulWidget {
  const ProgramsScreen({required this.navigation, super.key});

  final ProgramsNavigation navigation;

  @override
  ConsumerState<ProgramsScreen> createState() => _ProgramsScreenState();
}

class _ProgramsScreenState extends ConsumerState<ProgramsScreen> {
  Goal? _goal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final active = ref.watch(activeProgramProvider(null)).value;
    final programs = ref.watch(programsProvider(_goal));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appProgramsTitle,
              backLabel: l.commonActionBack,
              onBack: widget.navigation.onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  if (active != null) ...[
                    Eyebrow(l.appProgramsInProgress),
                    const SizedBox(height: OmeoTokens.space2),
                    ActiveProgramCard(
                      enrollment: active,
                      onOpen: widget.navigation.onActive,
                    ),
                    const SizedBox(height: OmeoTokens.space6),
                  ],
                  Eyebrow(l.appProgramsDiscover),
                  const SizedBox(height: OmeoTokens.space2),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OmeoChip(
                        label: l.appProgramsFilterAll,
                        selected: _goal == null,
                        onTap: () => setState(() => _goal = null),
                      ),
                      for (final g in Goal.values)
                        OmeoChip(
                          label: l.appProgramsGoal(g.value),
                          selected: _goal == g,
                          onTap: () => setState(() => _goal = g),
                        ),
                    ],
                  ),
                  const SizedBox(height: OmeoTokens.space4),
                  ...switch (programs) {
                    AsyncValue(:final value?) when value.isEmpty => [
                      EmptyState(
                        icon: OmeoIcons.flag,
                        title: l.appProgramsEmpty,
                      ),
                    ],
                    AsyncValue(:final value?) => [
                      for (final p in value) ...[
                        ProgramCard(
                          program: p,
                          onTap: () => widget.navigation.onProgram(p),
                        ),
                        const SizedBox(height: OmeoTokens.space3),
                      ],
                    ],
                    AsyncValue(:final error?) => [
                      EmptyState(
                        icon: OmeoIcons.alert,
                        title: l.appProgramsErrorTitle,
                        message: failureMessage(l, error),
                        actionLabel: l.commonActionRetry,
                        onAction: () => ref.invalidate(programsProvider),
                      ),
                    ],
                    _ => [
                      for (var i = 0; i < 3; i++) ...[
                        const Skeleton(height: 180, radius: OmeoTokens.rLg),
                        const SizedBox(height: OmeoTokens.space3),
                      ],
                    ],
                  },
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte verte du programme en cours : jour, avancement renvoyé par l'API.
class ActiveProgramCard extends StatelessWidget {
  const ActiveProgramCard({
    required this.enrollment,
    required this.onOpen,
    super.key,
  });

  final Enrollment enrollment;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final percent = enrollment.percent;
    return OmeoCard(
      variant: OmeoCardVariant.green,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              OmeoTag(
                l.appProgramsPreviewDay(enrollment.dayIndex),
                tone: OmeoTone.glass,
              ),
              const Spacer(),
              Text(
                l.appProgramsPercent(percent),
                style: text.titleMedium?.copyWith(color: OmeoTokens.cream50),
              ),
            ],
          ),
          const SizedBox(height: OmeoTokens.space3),
          Text(
            enrollment.program.name,
            style: text.headlineSmall?.copyWith(color: OmeoTokens.cream50),
          ),
          const SizedBox(height: OmeoTokens.space4),
          // Dessin de la barre à partir du pourcentage renvoyé.
          OmeoBar.onColor(progress: percent / 100),
          const SizedBox(height: OmeoTokens.space4),
          OmeoButton(
            label: l.appProgramsSeeDay,
            variant: OmeoButtonVariant.white,
            size: OmeoButtonSize.medium,
            expand: false,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

/// Carte d'un programme du catalogue.
class ProgramCard extends StatelessWidget {
  const ProgramCard({required this.program, required this.onTap, super.key});

  final ProgramSummary program;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return OmeoCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: program.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(OmeoTokens.rLg),
                ),
                child: RemoteImage(program.cover, height: 130),
              ),
              if (program.locked)
                PositionedDirectional(
                  top: 10,
                  end: 10,
                  child: OmeoTag.plus(l.appHomePlusTag),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(program.name, style: text.titleMedium),
                Text(
                  '${l.appProgramsWeeks(program.weeks)} · '
                  '${l.appProgramsGoal(program.goal.value)}',
                  style: text.labelSmall?.copyWith(color: t.text3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

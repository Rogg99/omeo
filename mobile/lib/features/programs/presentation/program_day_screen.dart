import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/formatters.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/content/presentation/remote_image.dart';
import 'package:omeo/features/programs/application/programs_controller.dart';
import 'package:omeo_api/omeo_api.dart'
    show
        Enrollment,
        EnrollmentStatusEnum,
        LevelInfo,
        ProgramDayView,
        ProgramDayViewStatusEnum,
        ProgramDayViewTasksInner,
        ProgramDayViewTasksInnerValidationEnum;

/// Destinations de PRG-03, PRG-04 et PRG-06, fournies par le routeur.
typedef ProgramDayNavigation = ({
  VoidCallback onBack,
  VoidCallback onWeek,
  ValueChanged<String> onRecipe,
  ValueChanged<String> onWorkout,

  /// Catalogue des programmes (aucun programme, ou fin de programme).
  VoidCallback onPrograms,

  /// Niveau atteint grâce à une tâche cochée (REW-03).
  ValueChanged<LevelInfo> onLevelUp,
});

/// Icône et ton d'un jour selon son statut (PRG-03, PRG-04).
(OmeoIcons, OmeoTone) dayStatusStyle(ProgramDayViewStatusEnum? status) =>
    switch (status) {
      ProgramDayViewStatusEnum.done => (OmeoIcons.check, OmeoTone.primary),
      ProgramDayViewStatusEnum.partial => (OmeoIcons.check, OmeoTone.warning),
      ProgramDayViewStatusEnum.missed => (OmeoIcons.x, OmeoTone.danger),
      ProgramDayViewStatusEnum.today => (OmeoIcons.flame, OmeoTone.accent),
      _ => (OmeoIcons.clock, OmeoTone.neutral),
    };

/// Programme · ma journée (PRG-03) : tâches, repas suggérés, séance et
/// conseil, avec navigation par jour. Bilan de fin (PRG-06) quand le
/// programme est terminé.
class ProgramDayScreen extends ConsumerStatefulWidget {
  const ProgramDayScreen({
    required this.navigation,
    super.key,
    this.initialDate,
  });

  final ProgramDayNavigation navigation;
  final DateTime? initialDate;

  @override
  ConsumerState<ProgramDayScreen> createState() => _ProgramDayScreenState();
}

class _ProgramDayScreenState extends ConsumerState<ProgramDayScreen> {
  late DateTime? _date = widget.initialDate;
  final _pending = <String>{};

  Future<void> _toggle(
    ProgramDayView day,
    ProgramDayViewTasksInner task,
  ) async {
    setState(() => _pending.add(task.id));
    unawaited(HapticFeedback.selectionClick());
    try {
      final rewards = await ref
          .read(programActionsProvider)
          .checkTask(task.id, done: !task.done, date: day.date);
      final level = rewards.levelUp;
      if (level != null && mounted) widget.navigation.onLevelUp(level);
    } on ApiFailure {
      // Déjà présenté par le bus global d'erreurs.
    } finally {
      if (mounted) setState(() => _pending.remove(task.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final enrollment = ref.watch(activeProgramProvider(_date));
    final value = enrollment.value;

    if (enrollment case AsyncValue(hasValue: true) when value != null) {
      if (value.status == EnrollmentStatusEnum.completed) {
        return ProgramReportView(
          enrollment: value,
          onNext: widget.navigation.onPrograms,
          onLater: widget.navigation.onBack,
        );
      }
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: value?.program.name ?? l.appProgramsTitle,
              eyebrow: value == null
                  ? null
                  : l.appProgramsPreviewDay(value.today.dayIndex),
              backLabel: l.commonActionBack,
              onBack: widget.navigation.onBack,
              trailing: value == null
                  ? null
                  : OmeoIconButton(
                      icon: OmeoIcons.calendar,
                      semanticLabel: l.appProgramsWeekView,
                      onPressed: widget.navigation.onWeek,
                    ),
            ),
            Expanded(
              child: switch (enrollment) {
                AsyncValue(hasValue: true) when value == null => EmptyState(
                  icon: OmeoIcons.flag,
                  title: l.appProgramsNoneTitle,
                  message: l.appProgramsNoneBody,
                  actionLabel: l.appProgramsNext,
                  onAction: widget.navigation.onPrograms,
                ),
                AsyncValue(hasValue: true) => _Day(
                  enrollment: value!,
                  pending: _pending,
                  navigation: widget.navigation,
                  onSelectDate: (d) => setState(() => _date = d),
                  onToggle: (task) => unawaited(_toggle(value.today, task)),
                ),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appProgramsDayError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(activeProgramProvider(_date)),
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

class _Day extends StatelessWidget {
  const _Day({
    required this.enrollment,
    required this.pending,
    required this.navigation,
    required this.onSelectDate,
    required this.onToggle,
  });

  final Enrollment enrollment;
  final Set<String> pending;
  final ProgramDayNavigation navigation;
  final ValueChanged<DateTime> onSelectDate;
  final ValueChanged<ProgramDayViewTasksInner> onToggle;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final day = enrollment.today;
    final recipes = day.suggestedRecipes ?? const [];
    final workout = day.workout;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Row(
          children: [
            for (final d in enrollment.week)
              Expanded(
                child: _WeekDay(
                  day: d,
                  selected: d.date == day.date,
                  label: DateFormat('EEEEE', locale).format(d.date),
                  semantics: l.appProgramsDaySemantics(
                    context.longDate(d.date),
                    l.appProgramsDayStatus(d.status?.value ?? ''),
                  ),
                  onTap: () => onSelectDate(d.date),
                ),
              ),
          ],
        ),
        const SizedBox(height: OmeoTokens.space6),
        SectionTitle(l.appProgramsTasksTitle),
        const SizedBox(height: OmeoTokens.space3),
        OmeoList(
          children: [
            for (final task in day.tasks)
              _TaskTile(
                task: task,
                pending: pending.contains(task.id),
                onToggle: () => onToggle(task),
              ),
          ],
        ),
        if (recipes.isNotEmpty) ...[
          const SizedBox(height: OmeoTokens.space6),
          SectionTitle(l.appProgramsSuggestedMeals),
          const SizedBox(height: OmeoTokens.space3),
          SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recipes.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final r = recipes[i];
                return SizedBox(
                  width: 220,
                  child: OmeoCard(
                    padding: EdgeInsets.zero,
                    onTap: () => navigation.onRecipe(r.id),
                    semanticLabel: r.name,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(OmeoTokens.rLg),
                          ),
                          child: RemoteImage(
                            r.image,
                            height: 110,
                            width: double.infinity,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.name,
                                style: text.titleSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (r.kcalPerServing != null)
                                Text(
                                  l.appContentKcalPerServing(r.kcalPerServing!),
                                  style: text.labelSmall?.copyWith(
                                    color: t.text3,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        if (workout != null) ...[
          const SizedBox(height: OmeoTokens.space4),
          OmeoCard(
            onTap: () => navigation.onWorkout(workout.id),
            semanticLabel: workout.name,
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(OmeoTokens.rMd),
                  child: RemoteImage(workout.cover, width: 64, height: 64),
                ),
                const SizedBox(width: OmeoTokens.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.appProgramsWorkoutOfDay,
                        style: text.labelSmall?.copyWith(color: t.text3),
                      ),
                      Text(
                        '${workout.name} · '
                        '${l.appTrainingMinutes(workout.durationS ~/ 60)}',
                        style: text.titleSmall,
                      ),
                    ],
                  ),
                ),
                const BadgeIcon(
                  OmeoIcons.play,
                  tone: OmeoTone.contrast,
                  round: true,
                ),
              ],
            ),
          ),
        ],
        if (day.tip != null) ...[
          const SizedBox(height: OmeoTokens.space3),
          OmeoCard(
            variant: OmeoCardVariant.accent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BadgeIcon(
                      OmeoIcons.lightbulb,
                      tone: OmeoTone.accent,
                      size: BadgeSize.small,
                    ),
                    const SizedBox(width: 10),
                    Text(l.appProgramsTipOfDay, style: text.titleSmall),
                  ],
                ),
                const SizedBox(height: OmeoTokens.space2),
                Text(day.tip!, style: text.bodySmall),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.day,
    required this.selected,
    required this.label,
    required this.semantics,
    required this.onTap,
  });

  final ProgramDayView day;
  final bool selected;
  final String label;
  final String semantics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.omeo;
    final (icon, tone) = dayStatusStyle(day.status);
    final colors = toneColors(t, tone);
    final upcoming =
        day.status == ProgramDayViewStatusEnum.upcoming || day.status == null;
    return Semantics(
      button: true,
      selected: selected,
      label: semantics,
      excludeSemantics: true,
      child: InkWell(
        onTap: upcoming ? null : onTap,
        borderRadius: BorderRadius.circular(OmeoTokens.rSm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: t.text3),
              ),
              const SizedBox(height: 6),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: upcoming ? t.surface2 : colors.background,
                  border: selected
                      ? Border.all(color: t.accent, width: 2)
                      : null,
                ),
                child: upcoming
                    ? null
                    : Center(
                        child: OmeoIcon(
                          icon,
                          size: 14,
                          color: colors.foreground,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.pending,
    required this.onToggle,
  });

  final ProgramDayViewTasksInner task;
  final bool pending;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final manual =
        task.validation == ProgramDayViewTasksInnerValidationEnum.manual;
    return Semantics(
      checked: task.done,
      child: OmeoListTile(
        leading: pending
            ? const OmeoSpinner(size: 24)
            : SelectionMark(selected: task.done, square: false),
        title: task.label,
        subtitle: task.done
            ? l.appProgramsTaskDone
            : manual
            ? l.appProgramsTaskManual
            : null,
        trailing: manual
            ? null
            : OmeoTag(
                l.appProgramsTaskAuto,
                tone: OmeoTone.neutral,
                icon: OmeoIcons.sparkles,
              ),
        showChevron: false,
        onTap: manual && !pending ? onToggle : null,
      ),
    );
  }
}

/// Bilan de fin (PRG-06) : avancement et assiduité renvoyés par l'API.
class ProgramReportView extends StatelessWidget {
  const ProgramReportView({
    required this.enrollment,
    required this.onNext,
    required this.onLater,
    super.key,
  });

  final Enrollment enrollment;
  final VoidCallback onNext;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final assiduity = enrollment.assiduityPercent;

    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: text.headlineSmall?.copyWith(color: OmeoTokens.cream50),
          ),
          Text(
            label,
            style: text.labelSmall?.copyWith(
              color: OmeoTokens.cream50.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
          children: [
            Center(
              child: OmeoTag(l.appProgramsFinishedTag, tone: OmeoTone.accent),
            ),
            const SizedBox(height: OmeoTokens.space4),
            Semantics(
              header: true,
              child: Text(
                l.appProgramsFinishedTitle,
                style: text.headlineLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: OmeoTokens.space2),
            Text(
              enrollment.program.name,
              style: text.bodyMedium?.copyWith(color: t.text2),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: OmeoTokens.space6),
            OmeoCard(
              variant: OmeoCardVariant.black,
              child: Row(
                children: [
                  stat(
                    l.appProgramsPercent(enrollment.percent),
                    l.appProgramsProgressLabel,
                  ),
                  if (assiduity != null)
                    stat(
                      l.appProgramsPercent(assiduity),
                      l.appProgramsAssiduity,
                    ),
                  stat(
                    context.number(enrollment.dayIndex),
                    l.appProgramsDaysLabel(enrollment.dayIndex),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OmeoButton(label: l.appProgramsNext, onPressed: onNext),
            const SizedBox(height: OmeoTokens.space1),
            OmeoButton(
              label: l.appProgramsLater,
              variant: OmeoButtonVariant.ghost,
              onPressed: onLater,
            ),
          ],
        ),
      ),
    );
  }
}

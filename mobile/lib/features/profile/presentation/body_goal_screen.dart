import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/formatters.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/units/units.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/auth/application/session.dart';
import 'package:omeo/features/auth/presentation/auth_widgets.dart';
import 'package:omeo/features/onboarding/data/onboarding_draft.dart';
import 'package:omeo/features/profile/application/profile_controllers.dart';
import 'package:omeo/features/profile/application/unit_preferences.dart';
import 'package:omeo/features/profile/presentation/goal_labels.dart';
import 'package:omeo/features/profile/presentation/settings_screens.dart';
import 'package:omeo/features/profile/presentation/unit_format.dart';
import 'package:omeo_api/omeo_api.dart';

/// Bornes acceptées par l'API (ProfileUpdate), en métrique.
const ({double min, double max}) _heightCmRange = (min: 100.0, max: 250.0);
const ({double min, double max}) _targetKgRange = (min: 30.0, max: 300.0);

/// Lit un nombre saisi avec une virgule ou un point.
double? _parse(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.').replaceAll(' ', ''));

/// Modifier corps et objectif (PRF-02). Le recalcul des objectifs est
/// annoncé avant l'enregistrement et fait par l'API.
class BodyGoalScreen extends ConsumerWidget {
  const BodyGoalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    if (me == null) {
      return const Scaffold(body: Center(child: OmeoSpinner()));
    }
    return _BodyGoalForm(me: me);
  }
}

class _BodyGoalForm extends ConsumerStatefulWidget {
  const _BodyGoalForm({required this.me});

  final Me me;

  @override
  ConsumerState<_BodyGoalForm> createState() => _BodyGoalFormState();
}

class _BodyGoalFormState extends ConsumerState<_BodyGoalForm> {
  late final TextEditingController _city;
  late final TextEditingController _height;
  late final TextEditingController _heightInches;
  late final TextEditingController _target;
  late DateTime? _birthDate;
  late Set<Goal> _goals;
  bool _submitted = false;

  MeProfile get _profile => widget.me.profile;
  UnitSystem get _weightUnit => widget.me.preferences.weightSystem;
  UnitSystem get _heightUnit => widget.me.preferences.heightSystem;

  /// Une décimale au plus, sans « .0 » pour une valeur entière.
  String _one(double v) {
    final tenths = (v * 10).round();
    return tenths % 10 == 0 ? '${tenths ~/ 10}' : '${tenths / 10}';
  }

  @override
  void initState() {
    super.initState();
    _city = TextEditingController(
      text: _profile.cityLabel ?? _profile.city?.name ?? '',
    );
    if (_heightUnit == UnitSystem.metric) {
      _height = TextEditingController(
        text: _profile.heightCm.round().toString(),
      );
      _heightInches = TextEditingController();
    } else {
      final ft = Units.cmToFeetInches(_profile.heightCm.toDouble());
      _height = TextEditingController(text: ft.feet.toString());
      _heightInches = TextEditingController(text: ft.inches.toString());
    }
    _target = TextEditingController(
      text: _one(
        Units.displayWeight(_profile.targetWeightKg.toDouble(), _weightUnit),
      ),
    );
    _birthDate = _profile.birthDate;
    _goals = _profile.goals.toSet();
  }

  @override
  void dispose() {
    _city.dispose();
    _height.dispose();
    _heightInches.dispose();
    _target.dispose();
    super.dispose();
  }

  /// Taille saisie, convertie en cm pour l'API (D23).
  double? get _heightCm {
    final main = _parse(_height.text);
    if (main == null) return null;
    if (_heightUnit == UnitSystem.metric) return main;
    final inches = _parse(_heightInches.text) ?? 0;
    return Units.feetInchesToCm(feet: main.floor(), inches: inches);
  }

  double? get _targetKg {
    final value = _parse(_target.text);
    return value == null ? null : Units.weightToApi(value, _weightUnit);
  }

  bool _inRange(double? v, ({double min, double max}) range) =>
      v != null && v >= range.min && v <= range.max;

  String _rangeError(
    AppLocalizations l,
    ({double min, double max}) range, {
    required bool weight,
  }) => weight
      ? l.appProfileRangeError(
          context.weight(range.min, _weightUnit),
          context.weight(range.max, _weightUnit),
        )
      : l.appProfileRangeError(
          context.height(range.min, _heightUnit),
          context.height(range.max, _heightUnit),
        );

  void _toggleGoal(Goal goal) {
    setState(() {
      if (!_goals.remove(goal)) {
        _goals
          ..add(goal)
          ..remove(incompatibleGoals[goal]);
      }
    });
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 30),
      firstDate: DateTime(now.year - 100),
      lastDate: DateTime(now.year - 13, now.month, now.day),
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() => _submitted = true);
    final height = _heightCm;
    final target = _targetKg;
    if (!_inRange(height, _heightCmRange) ||
        !_inRange(target, _targetKgRange) ||
        _goals.isEmpty) {
      return;
    }
    final city = _city.text.trim();
    final saved = await ref
        .read(profileSaverProvider.notifier)
        .save(
          ProfileUpdate(
            cityLabel: city.isEmpty ? null : city,
            birthDate: _birthDate,
            heightCm: (height! * 10).round() / 10,
            targetWeightKg: (target! * 10).round() / 10,
            goals: Goal.values.where(_goals.contains).toList(),
          ),
        );
    if (!mounted) return;
    if (saved == null) {
      final error = ref.read(profileSaverProvider).error;
      showOmeoToast(context, failureMessage(l, error ?? Object()));
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    showOmeoToast(
      context,
      l.appProfileSavedKcal(saved.targets.kcal),
      icon: OmeoIcons.check,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final saving = ref.watch(profileSaverProvider).isLoading;
    final heightOk = !_submitted || _inRange(_heightCm, _heightCmRange);
    final targetOk = !_submitted || _inRange(_targetKg, _targetKgRange);
    final decimal = [
      FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
    ];
    final metricHeight = _heightUnit == UnitSystem.metric;

    return BottomActionsScaffold(
      header: OmeoTopBar(
        title: l.appProfileBodyTitle,
        backLabel: l.commonActionClose,
        close: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OmeoTextField(
            controller: _city,
            label: l.appProfileFieldCity,
            icon: OmeoIcons.pin,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.addressCity],
          ),
          const SizedBox(height: OmeoTokens.space3),
          _DateField(
            label: l.appProfileFieldBirthDate,
            value: _birthDate == null ? '' : context.longDate(_birthDate!),
            onTap: () => unawaited(_pickBirthDate()),
          ),
          const SizedBox(height: OmeoTokens.space3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: OmeoTextField(
                  controller: _height,
                  label: l.appProfileFieldHeight,
                  icon: OmeoIcons.ruler,
                  unit: unitLabel(l, metricHeight ? 'cm' : 'feet'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: decimal,
                  state: heightOk
                      ? OmeoFieldState.normal
                      : OmeoFieldState.error,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              if (!metricHeight) ...[
                const SizedBox(width: OmeoTokens.space3),
                Expanded(
                  child: OmeoTextField(
                    controller: _heightInches,
                    label: unitLabel(l, 'inches'),
                    unit: unitLabel(l, 'inches'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: decimal,
                    state: heightOk
                        ? OmeoFieldState.normal
                        : OmeoFieldState.error,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ],
          ),
          if (!heightOk)
            _FieldError(_rangeError(l, _heightCmRange, weight: false)),
          const SizedBox(height: OmeoTokens.space3),
          OmeoTextField(
            label: l.appProfileFieldWeight,
            icon: OmeoIcons.scale,
            hint: context.weight(_profile.currentWeightKg, _weightUnit),
            help: l.appProfileWeightHelp,
            enabled: false,
          ),
          const SizedBox(height: OmeoTokens.space3),
          OmeoTextField(
            controller: _target,
            label: l.appProfileFieldTarget,
            icon: OmeoIcons.flag,
            unit: unitLabel(
              l,
              _weightUnit == UnitSystem.metric ? 'kg' : 'lb',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: decimal,
            state: targetOk ? OmeoFieldState.normal : OmeoFieldState.error,
            error: targetOk
                ? null
                : _rangeError(l, _targetKgRange, weight: true),
            onChanged: (_) => setState(() {}),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 8),
            child: Text(
              l.appProfileFieldGoals,
              style: text.labelMedium?.copyWith(color: t.text2),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final goal in Goal.values)
                OmeoChip(
                  label: goalLabel(l, goal),
                  selected: _goals.contains(goal),
                  icon: _goals.contains(goal) ? OmeoIcons.check : null,
                  onTap: () => _toggleGoal(goal),
                ),
            ],
          ),
          if (_submitted && _goals.isEmpty)
            _FieldError(l.appProfileGoalsRequired),
          const SizedBox(height: OmeoTokens.space4),
          OmeoBanner(
            icon: OmeoIcons.refresh,
            tone: OmeoTone.info,
            child: Text(l.appProfileRecalcNotice),
          ),
        ],
      ),
      actions: [
        OmeoButton(
          label: l.commonActionSave,
          loading: saving,
          onPressed: saving ? null : () => unawaited(_save()),
        ),
      ],
    );
  }
}

/// Champ en lecture seule qui ouvre un sélecteur (date de naissance).
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      value: value,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AbsorbPointer(
          child: OmeoTextField(
            label: label,
            icon: OmeoIcons.calendar,
            hint: value,
          ),
        ),
      ),
    );
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 6, 4, 0),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.omeo.danger),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' show Goal;

/// Libellé d'un objectif, repris de l'onboarding (ONB-06).
String goalLabel(AppLocalizations l, Goal goal) => switch (goal) {
  Goal.loseWeight => l.appOnboardingGoalLose,
  Goal.gainMuscle => l.appOnboardingGoalGain,
  Goal.eatBalanced => l.appOnboardingGoalBalanced,
  Goal.preventDiabetes => l.appOnboardingGoalDiabetes,
  Goal.preventHypertension => l.appOnboardingGoalHypertension,
};

/// Dates et heures des écrans du compte, de l'aide et des notifications.
/// Présentation seule : aucune opération sur les valeurs.
extension AccountDateFormat on BuildContext {
  String get _locale => Localizations.localeOf(this).toLanguageTag();

  /// « 9 nov. 2026 ».
  String mediumDate(DateTime date) => DateFormat.yMMMd(_locale).format(date);

  /// « 9 nov. 2026, 18:10 ».
  String dateTime(DateTime date) =>
      DateFormat.yMMMd(_locale).add_Hm().format(date);

  /// « 18:10 ».
  String time(DateTime date) => DateFormat.Hm(_locale).format(date);

  /// « lundi », jour ISO 1 (lundi) à 7 (dimanche).
  String weekdayName(int isoWeekday) =>
      // 1er janvier 2024 : un lundi.
      DateFormat.EEEE(_locale).format(DateTime(2024, 1, isoWeekday));
}

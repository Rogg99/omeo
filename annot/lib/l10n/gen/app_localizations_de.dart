// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get commonActionContinue => 'Weiter';

  @override
  String get commonActionBack => 'Zurück';

  @override
  String get commonActionCancel => 'Abbrechen';

  @override
  String get commonActionSave => 'Speichern';

  @override
  String get commonActionDelete => 'Löschen';

  @override
  String get commonActionRetry => 'Erneut versuchen';

  @override
  String get commonActionClose => 'Schließen';

  @override
  String get commonActionConfirm => 'Bestätigen';

  @override
  String get commonStateLoading => 'Wird geladen…';

  @override
  String get commonStateOffline =>
      'Keine Verbindung. Deine Daten werden gesendet, sobald du wieder online bist.';

  @override
  String get commonStatePendingSync => 'Wird berechnet';

  @override
  String get commonStateEmpty => 'Noch nichts';

  @override
  String commonUnitKcal(num value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal';
  }

  @override
  String commonUnitGrams(num value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString g';
  }

  @override
  String commonUnitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '$count Minute',
    );
    return '$_temp0';
  }

  @override
  String commonUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String get commonPlusName => 'Omeo Plus';

  @override
  String get commonPlusDiscover => 'Omeo Plus entdecken';

  @override
  String get commonActionView => 'Ansehen';

  @override
  String get errorsValidationError => 'Einige Angaben sind ungültig.';

  @override
  String get errorsInvalidCredentials => 'E-Mail oder Passwort ist falsch.';

  @override
  String get errorsTokenExpired =>
      'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.';

  @override
  String get errorsNotAuthenticated => 'Melde dich an, um fortzufahren.';

  @override
  String get errorsPlanRequired => 'Diese Funktion gehört zu Omeo Plus.';

  @override
  String errorsQuotaExceeded(String resetsAt) {
    return 'Du hast dein Limit erreicht. Es wird $resetsAt zurückgesetzt.';
  }

  @override
  String get errorsEmailNotVerified =>
      'Bestätige deine E-Mail-Adresse, um fortzufahren.';

  @override
  String get errorsAccountSuspended =>
      'Dein Konto ist gesperrt. Bitte wende dich an den Support.';

  @override
  String get errorsUpgradeRequired =>
      'Eine neue Version von Omeo ist erforderlich.';

  @override
  String get errorsRateLimited =>
      'Zu viele Versuche. Versuche es gleich noch einmal.';

  @override
  String get errorsAnalysisRejected =>
      'Das Gericht konnte nicht erkannt werden. Versuche es mit einem schärferen Foto.';

  @override
  String get errorsServerError =>
      'Bei uns ist ein Problem aufgetreten. Bitte versuche es erneut.';

  @override
  String get errorsStepUpRequired =>
      'Gib deinen Authentifizierungscode ein, um zu bestätigen.';

  @override
  String get errorsSelfApprovalForbidden =>
      'Eine andere Person muss diese Aktion freigeben.';

  @override
  String get errorsConflict =>
      'Diese Aktion ist im aktuellen Zustand deines Kontos nicht möglich.';

  @override
  String get errorsNotFound => 'Nicht gefunden.';

  @override
  String get errorsForbidden => 'Du hast keinen Zugriff auf diese Aktion.';

  @override
  String get errorsMfaRequired =>
      'Dieses Konto kann sich nur im Administrationsbereich anmelden.';

  @override
  String get errorsCaptchaFailed =>
      'Die Anti-Bot-Prüfung ist fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get errorsNetworkError =>
      'Unsere Server sind nicht erreichbar. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get errorsForbiddenRole => 'Ton rôle ne permet pas cette action.';

  @override
  String get errorsCsrfFailed => 'La page a expiré. Recharge-la puis réessaie.';

  @override
  String get errorsApprovalPending =>
      'Une demande identique attend déjà une validation.';

  @override
  String get errorsInvalidMfaCode => 'Code incorrect. Réessaie.';

  @override
  String get annotName => 'Omeo Annot';

  @override
  String get annotLoginTitle => 'Check meals, earn on every right answer';

  @override
  String get annotLoginSubtitle => 'Sign in with your Omeo account.';

  @override
  String get annotLoginEmail => 'Email';

  @override
  String get annotLoginPassword => 'Password';

  @override
  String get annotLoginSubmit => 'Sign in';

  @override
  String get annotLoginMfaUnsupported =>
      'This account requires two-factor authentication: use an annotator account.';

  @override
  String get annotLoginShowPassword => 'Show password';

  @override
  String get annotLoginHidePassword => 'Hide password';

  @override
  String get annotInviteTitle => 'Your invitation code';

  @override
  String get annotInviteSubtitle =>
      'The Omeo team gave you a 10-character code. It links you to your country.';

  @override
  String get annotInviteField => 'Code';

  @override
  String get annotInviteSubmit => 'Confirm';

  @override
  String get annotInviteInvalid => 'Invalid or expired code.';

  @override
  String get annotInviteLogout => 'Switch account';

  @override
  String get annotHomeTitle => 'Tasks';

  @override
  String annotHomeCountry(String country) {
    return 'Country: $country';
  }

  @override
  String get annotHomeRewardRule => '\$0.02 per correct answer, paid weekly';

  @override
  String get annotHomeVerifyTitle => 'Check the recognized dish';

  @override
  String get annotHomeVerifyBody => 'One photo, one question, one answer';

  @override
  String get annotHomeStart => 'Start';

  @override
  String get annotHomeEmpty => 'No cards right now. Come back a little later.';

  @override
  String get annotHomeRefresh => 'Refresh';

  @override
  String annotCardProgress(String current, String total) {
    return 'Card $current of $total';
  }

  @override
  String get annotCardQuestionLabel => 'Question';

  @override
  String annotCardQuestion(String dish) {
    return 'Is this dish: $dish?';
  }

  @override
  String annotCardConfidence(String percent) {
    return 'AI confidence: $percent%';
  }

  @override
  String get annotCardZoomHint => 'Pinch to zoom';

  @override
  String get annotCardYes => 'Yes, that\'s right';

  @override
  String get annotCardNo => 'No, it\'s another dish';

  @override
  String get annotCardSkip => 'I don\'t know';

  @override
  String get annotCardUnusable => 'Unusable photo';

  @override
  String get annotCardSubmit => 'Confirm and next';

  @override
  String get annotCardQuit => 'Quit';

  @override
  String get annotCardSent => 'Answer sent';

  @override
  String get annotCardUndo => 'Undo';

  @override
  String get annotCardPhotoError => 'Photo unavailable';

  @override
  String get annotUnusableTitle => 'Why is it unusable?';

  @override
  String get annotUnusableBlurry => 'Blurry';

  @override
  String get annotUnusableNoFood => 'No food';

  @override
  String get annotUnusableAmbiguous => 'Several dishes mixed';

  @override
  String get annotCorrectionTitle => 'It\'s rather…';

  @override
  String get annotCorrectionAi => 'Other AI ideas';

  @override
  String get annotCorrectionFamilies => 'By family';

  @override
  String annotCorrectionSubmit(String dish) {
    return 'Confirm: $dish';
  }

  @override
  String get annotCorrectionPick => 'Pick a dish';

  @override
  String get annotCorrectionEmpty => 'No other known dish in your country yet.';

  @override
  String get annotFamilySauce => 'Sauces';

  @override
  String get annotFamilyGrill => 'Grills';

  @override
  String get annotFamilyStarch => 'Starches';

  @override
  String get annotFamilyFritter => 'Fritters';

  @override
  String get annotFamilySoup => 'Soups';

  @override
  String get annotFamilyStreet => 'Street food';

  @override
  String get annotFamilyOther => 'Other';

  @override
  String get annotDoneTitle => 'Set complete';

  @override
  String annotDoneBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count answers sent',
      one: '$count answer sent',
    );
    return '$_temp0. Thank you!';
  }

  @override
  String get annotDoneAgain => 'Continue';

  @override
  String get annotDoneHome => 'Back to tasks';

  @override
  String get annotMeTitle => 'Me';

  @override
  String get annotMeStatusActive => 'Active account';

  @override
  String get annotMeStatusSuspended => 'Suspended account';

  @override
  String annotMeSince(String date) {
    return 'Annotator since $date';
  }

  @override
  String get annotMeLogout => 'Sign out';

  @override
  String get annotNavTasks => 'Tasks';

  @override
  String get annotNavMe => 'Me';

  @override
  String get annotErrorNotAnnotator => 'This account is not an annotator.';

  @override
  String get annotErrorCardGone =>
      'This card has already been decided. Moving to the next one.';
}

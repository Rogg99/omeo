// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonActionContinue => 'Continue';

  @override
  String get commonActionBack => 'Back';

  @override
  String get commonActionCancel => 'Cancel';

  @override
  String get commonActionSave => 'Save';

  @override
  String get commonActionDelete => 'Delete';

  @override
  String get commonActionRetry => 'Retry';

  @override
  String get commonActionClose => 'Close';

  @override
  String get commonActionConfirm => 'Confirm';

  @override
  String get commonStateLoading => 'Loading…';

  @override
  String get commonStateOffline =>
      'No connection. Your data will be sent when you\'re back online.';

  @override
  String get commonStatePendingSync => 'Calculating';

  @override
  String get commonStateEmpty => 'Nothing yet';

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
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String commonUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get commonPlusName => 'Omeo Plus';

  @override
  String get commonPlusDiscover => 'Discover Omeo Plus';

  @override
  String get commonActionView => 'View';

  @override
  String get errorsValidationError => 'Some information is invalid.';

  @override
  String get errorsInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errorsTokenExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorsNotAuthenticated => 'Sign in to continue.';

  @override
  String get errorsPlanRequired => 'This feature is part of Omeo Plus.';

  @override
  String errorsQuotaExceeded(String resetsAt) {
    return 'You\'ve reached your limit. It resets $resetsAt.';
  }

  @override
  String get errorsEmailNotVerified => 'Verify your email to continue.';

  @override
  String get errorsAccountSuspended =>
      'Your account is suspended. Please contact support.';

  @override
  String get errorsUpgradeRequired => 'A new version of Omeo is required.';

  @override
  String get errorsRateLimited => 'Too many attempts. Try again in a moment.';

  @override
  String get errorsAnalysisRejected =>
      'We couldn\'t recognise the dish. Try a sharper photo.';

  @override
  String get errorsServerError =>
      'Something went wrong on our side. Please try again.';

  @override
  String get errorsStepUpRequired =>
      'Enter your authentication code to confirm.';

  @override
  String get errorsSelfApprovalForbidden =>
      'Someone else must approve this action.';

  @override
  String get errorsConflict =>
      'This action isn\'t possible in your account\'s current state.';

  @override
  String get errorsNotFound => 'Not found.';

  @override
  String get errorsForbidden => 'You don\'t have access to this action.';

  @override
  String get errorsMfaRequired =>
      'This account can only sign in from the admin area.';

  @override
  String get errorsCaptchaFailed =>
      'The anti-bot check failed. Please try again.';

  @override
  String get errorsNetworkError =>
      'We can\'t reach our servers. Check your connection and try again.';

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

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get commonActionContinue => 'Continuar';

  @override
  String get commonActionBack => 'Atrás';

  @override
  String get commonActionCancel => 'Cancelar';

  @override
  String get commonActionSave => 'Guardar';

  @override
  String get commonActionDelete => 'Eliminar';

  @override
  String get commonActionRetry => 'Reintentar';

  @override
  String get commonActionClose => 'Cerrar';

  @override
  String get commonActionConfirm => 'Confirmar';

  @override
  String get commonStateLoading => 'Cargando…';

  @override
  String get commonStateOffline =>
      'Sin conexión. Tus datos se enviarán cuando vuelva la red.';

  @override
  String get commonStatePendingSync => 'Calculando';

  @override
  String get commonStateEmpty => 'Nada por ahora';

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
      other: '$count minutos',
      one: '$count minuto',
    );
    return '$_temp0';
  }

  @override
  String commonUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String get commonPlusName => 'Omeo Plus';

  @override
  String get commonPlusDiscover => 'Descubre Omeo Plus';

  @override
  String get commonActionView => 'Ver';

  @override
  String get errorsValidationError => 'Algunos datos no son válidos.';

  @override
  String get errorsInvalidCredentials => 'Email o contraseña incorrectos.';

  @override
  String get errorsTokenExpired =>
      'Tu sesión ha caducado. Vuelve a iniciar sesión.';

  @override
  String get errorsNotAuthenticated => 'Inicia sesión para continuar.';

  @override
  String get errorsPlanRequired => 'Esta función forma parte de Omeo Plus.';

  @override
  String errorsQuotaExceeded(String resetsAt) {
    return 'Has alcanzado tu límite. Se reinicia $resetsAt.';
  }

  @override
  String get errorsEmailNotVerified => 'Verifica tu email para continuar.';

  @override
  String get errorsAccountSuspended =>
      'Tu cuenta está suspendida. Contacta con el soporte.';

  @override
  String get errorsUpgradeRequired => 'Se necesita una nueva versión de Omeo.';

  @override
  String get errorsRateLimited =>
      'Demasiados intentos. Vuelve a intentarlo en unos instantes.';

  @override
  String get errorsAnalysisRejected =>
      'No hemos podido reconocer el plato. Prueba con una foto más nítida.';

  @override
  String get errorsServerError =>
      'Ha ocurrido un problema por nuestra parte. Vuelve a intentarlo.';

  @override
  String get errorsStepUpRequired =>
      'Introduce tu código de autenticación para confirmar.';

  @override
  String get errorsSelfApprovalForbidden =>
      'Otra persona debe aprobar esta acción.';

  @override
  String get errorsConflict =>
      'Esta acción no es posible en el estado actual de tu cuenta.';

  @override
  String get errorsNotFound => 'No encontrado.';

  @override
  String get errorsForbidden => 'No tienes acceso a esta acción.';

  @override
  String get errorsMfaRequired =>
      'Esta cuenta solo puede iniciar sesión desde el espacio de administración.';

  @override
  String get errorsCaptchaFailed =>
      'La verificación antirrobots ha fallado. Vuelve a intentarlo.';

  @override
  String get errorsNetworkError =>
      'No podemos contactar con nuestros servidores. Comprueba tu conexión y vuelve a intentarlo.';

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

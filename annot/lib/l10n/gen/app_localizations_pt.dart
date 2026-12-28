// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get commonActionContinue => 'Continuar';

  @override
  String get commonActionBack => 'Voltar';

  @override
  String get commonActionCancel => 'Cancelar';

  @override
  String get commonActionSave => 'Salvar';

  @override
  String get commonActionDelete => 'Excluir';

  @override
  String get commonActionRetry => 'Tentar de novo';

  @override
  String get commonActionClose => 'Fechar';

  @override
  String get commonActionConfirm => 'Confirmar';

  @override
  String get commonStateLoading => 'Carregando…';

  @override
  String get commonStateOffline =>
      'Sem conexão. Seus dados serão enviados quando a rede voltar.';

  @override
  String get commonStatePendingSync => 'Calculando';

  @override
  String get commonStateEmpty => 'Nada por enquanto';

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
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get commonPlusName => 'Omeo Plus';

  @override
  String get commonPlusDiscover => 'Conheça o Omeo Plus';

  @override
  String get commonActionView => 'Ver';

  @override
  String get errorsValidationError => 'Algumas informações são inválidas.';

  @override
  String get errorsInvalidCredentials => 'E-mail ou senha incorretos.';

  @override
  String get errorsTokenExpired => 'Sua sessão expirou. Entre novamente.';

  @override
  String get errorsNotAuthenticated => 'Entre para continuar.';

  @override
  String get errorsPlanRequired => 'Este recurso faz parte do Omeo Plus.';

  @override
  String errorsQuotaExceeded(String resetsAt) {
    return 'Você atingiu seu limite. Ele é renovado $resetsAt.';
  }

  @override
  String get errorsEmailNotVerified => 'Verifique seu e-mail para continuar.';

  @override
  String get errorsAccountSuspended =>
      'Sua conta está suspensa. Fale com o suporte.';

  @override
  String get errorsUpgradeRequired => 'É necessária uma nova versão do Omeo.';

  @override
  String get errorsRateLimited =>
      'Tentativas demais. Tente de novo em instantes.';

  @override
  String get errorsAnalysisRejected =>
      'Não foi possível reconhecer o prato. Tente uma foto mais nítida.';

  @override
  String get errorsServerError =>
      'Ocorreu um problema do nosso lado. Tente de novo.';

  @override
  String get errorsStepUpRequired =>
      'Digite seu código de autenticação para confirmar.';

  @override
  String get errorsSelfApprovalForbidden =>
      'Outra pessoa precisa aprovar esta ação.';

  @override
  String get errorsConflict =>
      'Esta ação não é possível no estado atual da sua conta.';

  @override
  String get errorsNotFound => 'Não encontrado.';

  @override
  String get errorsForbidden => 'Você não tem acesso a esta ação.';

  @override
  String get errorsMfaRequired =>
      'Esta conta só pode entrar pelo espaço de administração.';

  @override
  String get errorsCaptchaFailed =>
      'A verificação antirrobô falhou. Tente de novo.';

  @override
  String get errorsNetworkError =>
      'Não conseguimos acessar nossos servidores. Verifique sua conexão e tente de novo.';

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

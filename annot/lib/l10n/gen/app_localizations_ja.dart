// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get commonActionContinue => '続ける';

  @override
  String get commonActionBack => '戻る';

  @override
  String get commonActionCancel => 'キャンセル';

  @override
  String get commonActionSave => '保存';

  @override
  String get commonActionDelete => '削除';

  @override
  String get commonActionRetry => '再試行';

  @override
  String get commonActionClose => '閉じる';

  @override
  String get commonActionConfirm => '確認';

  @override
  String get commonStateLoading => '読み込み中…';

  @override
  String get commonStateOffline => '接続がありません。オンラインに戻るとデータが送信されます。';

  @override
  String get commonStatePendingSync => '計算中';

  @override
  String get commonStateEmpty => 'まだ何もありません';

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
      other: '$count分',
    );
    return '$_temp0';
  }

  @override
  String commonUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String get commonPlusName => 'Omeo Plus';

  @override
  String get commonPlusDiscover => 'Omeo Plusを見る';

  @override
  String get commonActionView => '見る';

  @override
  String get errorsValidationError => '入力内容に誤りがあります。';

  @override
  String get errorsInvalidCredentials => 'メールアドレスまたはパスワードが正しくありません。';

  @override
  String get errorsTokenExpired => 'セッションの有効期限が切れました。もう一度ログインしてください。';

  @override
  String get errorsNotAuthenticated => '続けるにはログインしてください。';

  @override
  String get errorsPlanRequired => 'この機能はOmeo Plusに含まれています。';

  @override
  String errorsQuotaExceeded(String resetsAt) {
    return '上限に達しました。$resetsAtにリセットされます。';
  }

  @override
  String get errorsEmailNotVerified => '続けるにはメールアドレスを確認してください。';

  @override
  String get errorsAccountSuspended => 'アカウントは停止されています。サポートにお問い合わせください。';

  @override
  String get errorsUpgradeRequired => 'Omeoの新しいバージョンが必要です。';

  @override
  String get errorsRateLimited => '試行回数が多すぎます。しばらくしてからもう一度お試しください。';

  @override
  String get errorsAnalysisRejected => '料理を認識できませんでした。もっと鮮明な写真でお試しください。';

  @override
  String get errorsServerError => 'こちら側で問題が発生しました。もう一度お試しください。';

  @override
  String get errorsStepUpRequired => '確認のため認証コードを入力してください。';

  @override
  String get errorsSelfApprovalForbidden => 'この操作は別の人による承認が必要です。';

  @override
  String get errorsConflict => '現在のアカウントの状態ではこの操作はできません。';

  @override
  String get errorsNotFound => '見つかりません。';

  @override
  String get errorsForbidden => 'この操作へのアクセス権がありません。';

  @override
  String get errorsMfaRequired => 'このアカウントは管理画面からのみログインできます。';

  @override
  String get errorsCaptchaFailed => 'ボット対策の確認に失敗しました。もう一度お試しください。';

  @override
  String get errorsNetworkError => 'サーバーに接続できません。接続を確認して、もう一度お試しください。';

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

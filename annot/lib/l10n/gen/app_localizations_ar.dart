// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get commonActionContinue => 'متابعة';

  @override
  String get commonActionBack => 'رجوع';

  @override
  String get commonActionCancel => 'إلغاء';

  @override
  String get commonActionSave => 'حفظ';

  @override
  String get commonActionDelete => 'حذف';

  @override
  String get commonActionRetry => 'إعادة المحاولة';

  @override
  String get commonActionClose => 'إغلاق';

  @override
  String get commonActionConfirm => 'تأكيد';

  @override
  String get commonStateLoading => 'جارٍ التحميل…';

  @override
  String get commonStateOffline =>
      'لا يوجد اتصال. ستُرسَل بياناتك عند عودة الشبكة.';

  @override
  String get commonStatePendingSync => 'جارٍ الحساب';

  @override
  String get commonStateEmpty => 'لا شيء حتى الآن';

  @override
  String commonUnitKcal(num value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString سعرة';
  }

  @override
  String commonUnitGrams(num value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString غ';
  }

  @override
  String commonUnitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: '$count دقيقة',
    );
    return '$_temp0';
  }

  @override
  String commonUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '$count يوم',
    );
    return '$_temp0';
  }

  @override
  String get commonPlusName => 'Omeo Plus';

  @override
  String get commonPlusDiscover => 'اكتشف Omeo Plus';

  @override
  String get commonActionView => 'عرض';

  @override
  String get errorsValidationError => 'بعض المعلومات غير صالحة.';

  @override
  String get errorsInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorsTokenExpired => 'انتهت صلاحية جلستك. سجّل الدخول مجددًا.';

  @override
  String get errorsNotAuthenticated => 'سجّل الدخول للمتابعة.';

  @override
  String get errorsPlanRequired => 'هذه الميزة جزء من Omeo Plus.';

  @override
  String errorsQuotaExceeded(String resetsAt) {
    return 'لقد بلغت الحد المسموح. يُعاد ضبطه $resetsAt.';
  }

  @override
  String get errorsEmailNotVerified => 'أكّد بريدك الإلكتروني للمتابعة.';

  @override
  String get errorsAccountSuspended => 'حسابك معلّق. تواصل مع الدعم.';

  @override
  String get errorsUpgradeRequired => 'يلزم إصدار جديد من Omeo.';

  @override
  String get errorsRateLimited => 'محاولات كثيرة جدًا. أعد المحاولة بعد قليل.';

  @override
  String get errorsAnalysisRejected =>
      'تعذّر التعرّف على الطبق. جرّب صورة أوضح.';

  @override
  String get errorsServerError => 'حدثت مشكلة من جهتنا. أعد المحاولة.';

  @override
  String get errorsStepUpRequired => 'أدخل رمز المصادقة للتأكيد.';

  @override
  String get errorsSelfApprovalForbidden =>
      'يجب أن يوافق شخص آخر على هذا الإجراء.';

  @override
  String get errorsConflict =>
      'لا يمكن تنفيذ هذا الإجراء في الحالة الحالية لحسابك.';

  @override
  String get errorsNotFound => 'غير موجود.';

  @override
  String get errorsForbidden => 'ليست لديك صلاحية لهذا الإجراء.';

  @override
  String get errorsMfaRequired =>
      'لا يمكن لهذا الحساب تسجيل الدخول إلا من مساحة الإدارة.';

  @override
  String get errorsCaptchaFailed =>
      'فشل التحقق من أنك لست روبوتًا. أعد المحاولة.';

  @override
  String get errorsNetworkError =>
      'تعذّر الوصول إلى خوادمنا. تحقّق من اتصالك وأعد المحاولة.';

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

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('pt'),
    Locale('zh'),
  ];

  /// No description provided for @commonActionContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get commonActionContinue;

  /// No description provided for @commonActionBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get commonActionBack;

  /// No description provided for @commonActionCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonActionCancel;

  /// No description provided for @commonActionSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonActionSave;

  /// No description provided for @commonActionDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonActionDelete;

  /// No description provided for @commonActionRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonActionRetry;

  /// No description provided for @commonActionClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get commonActionClose;

  /// No description provided for @commonActionConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get commonActionConfirm;

  /// No description provided for @commonStateLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get commonStateLoading;

  /// No description provided for @commonStateOffline.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion. Tes données seront envoyées au retour du réseau.'**
  String get commonStateOffline;

  /// No description provided for @commonStatePendingSync.
  ///
  /// In fr, this message translates to:
  /// **'En cours de calcul'**
  String get commonStatePendingSync;

  /// No description provided for @commonStateEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien pour l\'instant'**
  String get commonStateEmpty;

  /// No description provided for @commonUnitKcal.
  ///
  /// In fr, this message translates to:
  /// **'{value} kcal'**
  String commonUnitKcal(num value);

  /// No description provided for @commonUnitGrams.
  ///
  /// In fr, this message translates to:
  /// **'{value} g'**
  String commonUnitGrams(num value);

  /// No description provided for @commonUnitMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one {{count} minute} other {{count} minutes}}'**
  String commonUnitMinutes(int count);

  /// No description provided for @commonUnitDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one {{count} jour} other {{count} jours}}'**
  String commonUnitDays(int count);

  /// No description provided for @commonPlusName.
  ///
  /// In fr, this message translates to:
  /// **'Omeo Plus'**
  String get commonPlusName;

  /// No description provided for @commonPlusDiscover.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir Omeo Plus'**
  String get commonPlusDiscover;

  /// No description provided for @commonActionView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get commonActionView;

  /// No description provided for @errorsValidationError.
  ///
  /// In fr, this message translates to:
  /// **'Certaines informations sont invalides.'**
  String get errorsValidationError;

  /// No description provided for @errorsInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Email ou mot de passe incorrect.'**
  String get errorsInvalidCredentials;

  /// No description provided for @errorsTokenExpired.
  ///
  /// In fr, this message translates to:
  /// **'Ta session a expiré. Reconnecte-toi.'**
  String get errorsTokenExpired;

  /// No description provided for @errorsNotAuthenticated.
  ///
  /// In fr, this message translates to:
  /// **'Connecte-toi pour continuer.'**
  String get errorsNotAuthenticated;

  /// No description provided for @errorsPlanRequired.
  ///
  /// In fr, this message translates to:
  /// **'Cette fonctionnalité fait partie d\'Omeo Plus.'**
  String get errorsPlanRequired;

  /// No description provided for @errorsQuotaExceeded.
  ///
  /// In fr, this message translates to:
  /// **'Tu as atteint ta limite. Elle se réinitialise {resetsAt}.'**
  String errorsQuotaExceeded(String resetsAt);

  /// No description provided for @errorsEmailNotVerified.
  ///
  /// In fr, this message translates to:
  /// **'Vérifie ton email pour continuer.'**
  String get errorsEmailNotVerified;

  /// No description provided for @errorsAccountSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Ton compte est suspendu. Contacte le support.'**
  String get errorsAccountSuspended;

  /// No description provided for @errorsUpgradeRequired.
  ///
  /// In fr, this message translates to:
  /// **'Une nouvelle version d\'Omeo est nécessaire.'**
  String get errorsUpgradeRequired;

  /// No description provided for @errorsRateLimited.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessaie dans quelques instants.'**
  String get errorsRateLimited;

  /// No description provided for @errorsAnalysisRejected.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de reconnaître le plat. Essaie avec une photo plus nette.'**
  String get errorsAnalysisRejected;

  /// No description provided for @errorsServerError.
  ///
  /// In fr, this message translates to:
  /// **'Un problème est survenu de notre côté. Réessaie.'**
  String get errorsServerError;

  /// No description provided for @errorsStepUpRequired.
  ///
  /// In fr, this message translates to:
  /// **'Saisis ton code d\'authentification pour confirmer.'**
  String get errorsStepUpRequired;

  /// No description provided for @errorsSelfApprovalForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Une autre personne doit valider cette action.'**
  String get errorsSelfApprovalForbidden;

  /// No description provided for @errorsConflict.
  ///
  /// In fr, this message translates to:
  /// **'Cette action n\'est pas possible dans l\'état actuel de ton compte.'**
  String get errorsConflict;

  /// No description provided for @errorsNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Introuvable.'**
  String get errorsNotFound;

  /// No description provided for @errorsForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Tu n\'as pas accès à cette action.'**
  String get errorsForbidden;

  /// No description provided for @errorsMfaRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte se connecte uniquement depuis l\'espace d\'administration.'**
  String get errorsMfaRequired;

  /// No description provided for @errorsCaptchaFailed.
  ///
  /// In fr, this message translates to:
  /// **'La vérification anti-robot a échoué. Réessaie.'**
  String get errorsCaptchaFailed;

  /// No description provided for @errorsNetworkError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de joindre nos serveurs. Vérifie ta connexion et réessaie.'**
  String get errorsNetworkError;

  /// No description provided for @errorsForbiddenRole.
  ///
  /// In fr, this message translates to:
  /// **'Ton rôle ne permet pas cette action.'**
  String get errorsForbiddenRole;

  /// No description provided for @errorsCsrfFailed.
  ///
  /// In fr, this message translates to:
  /// **'La page a expiré. Recharge-la puis réessaie.'**
  String get errorsCsrfFailed;

  /// No description provided for @errorsApprovalPending.
  ///
  /// In fr, this message translates to:
  /// **'Une demande identique attend déjà une validation.'**
  String get errorsApprovalPending;

  /// No description provided for @errorsInvalidMfaCode.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect. Réessaie.'**
  String get errorsInvalidMfaCode;

  /// No description provided for @annotName.
  ///
  /// In fr, this message translates to:
  /// **'Omeo Annot'**
  String get annotName;

  /// No description provided for @annotLoginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifie les repas, gagne à chaque bonne réponse'**
  String get annotLoginTitle;

  /// No description provided for @annotLoginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connecte-toi avec ton compte Omeo.'**
  String get annotLoginSubtitle;

  /// No description provided for @annotLoginEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get annotLoginEmail;

  /// No description provided for @annotLoginPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get annotLoginPassword;

  /// No description provided for @annotLoginSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get annotLoginSubmit;

  /// No description provided for @annotLoginMfaUnsupported.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte demande une double authentification : utilise un compte annotateur.'**
  String get annotLoginMfaUnsupported;

  /// No description provided for @annotLoginShowPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get annotLoginShowPassword;

  /// No description provided for @annotLoginHidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get annotLoginHidePassword;

  /// No description provided for @annotInviteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ton code d\'invitation'**
  String get annotInviteTitle;

  /// No description provided for @annotInviteSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'L\'équipe Omeo t\'a remis un code de 10 caractères. Il te rattache à ton pays.'**
  String get annotInviteSubtitle;

  /// No description provided for @annotInviteField.
  ///
  /// In fr, this message translates to:
  /// **'Code'**
  String get annotInviteField;

  /// No description provided for @annotInviteSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get annotInviteSubmit;

  /// No description provided for @annotInviteInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Code invalide ou expiré.'**
  String get annotInviteInvalid;

  /// No description provided for @annotInviteLogout.
  ///
  /// In fr, this message translates to:
  /// **'Changer de compte'**
  String get annotInviteLogout;

  /// No description provided for @annotHomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tâches'**
  String get annotHomeTitle;

  /// No description provided for @annotHomeCountry.
  ///
  /// In fr, this message translates to:
  /// **'Pays : {country}'**
  String annotHomeCountry(String country);

  /// No description provided for @annotHomeRewardRule.
  ///
  /// In fr, this message translates to:
  /// **'0,02 \$ par réponse correcte, payés chaque semaine'**
  String get annotHomeRewardRule;

  /// No description provided for @annotHomeVerifyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier le plat reconnu'**
  String get annotHomeVerifyTitle;

  /// No description provided for @annotHomeVerifyBody.
  ///
  /// In fr, this message translates to:
  /// **'Une photo, une question, une réponse'**
  String get annotHomeVerifyBody;

  /// No description provided for @annotHomeStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get annotHomeStart;

  /// No description provided for @annotHomeEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune carte pour l\'instant. Reviens un peu plus tard.'**
  String get annotHomeEmpty;

  /// No description provided for @annotHomeRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get annotHomeRefresh;

  /// No description provided for @annotCardProgress.
  ///
  /// In fr, this message translates to:
  /// **'Carte {current} sur {total}'**
  String annotCardProgress(String current, String total);

  /// No description provided for @annotCardQuestionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Question'**
  String get annotCardQuestionLabel;

  /// No description provided for @annotCardQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Ce plat est-il : {dish} ?'**
  String annotCardQuestion(String dish);

  /// No description provided for @annotCardConfidence.
  ///
  /// In fr, this message translates to:
  /// **'Confiance de l\'IA : {percent} %'**
  String annotCardConfidence(String percent);

  /// No description provided for @annotCardZoomHint.
  ///
  /// In fr, this message translates to:
  /// **'Pince pour zoomer'**
  String get annotCardZoomHint;

  /// No description provided for @annotCardYes.
  ///
  /// In fr, this message translates to:
  /// **'Oui, c\'est bien ça'**
  String get annotCardYes;

  /// No description provided for @annotCardNo.
  ///
  /// In fr, this message translates to:
  /// **'Non, c\'est un autre plat'**
  String get annotCardNo;

  /// No description provided for @annotCardSkip.
  ///
  /// In fr, this message translates to:
  /// **'Je ne sais pas'**
  String get annotCardSkip;

  /// No description provided for @annotCardUnusable.
  ///
  /// In fr, this message translates to:
  /// **'Photo inexploitable'**
  String get annotCardUnusable;

  /// No description provided for @annotCardSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Valider et suivante'**
  String get annotCardSubmit;

  /// No description provided for @annotCardQuit.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get annotCardQuit;

  /// No description provided for @annotCardSent.
  ///
  /// In fr, this message translates to:
  /// **'Avis envoyé'**
  String get annotCardSent;

  /// No description provided for @annotCardUndo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get annotCardUndo;

  /// No description provided for @annotCardPhotoError.
  ///
  /// In fr, this message translates to:
  /// **'Photo indisponible'**
  String get annotCardPhotoError;

  /// No description provided for @annotUnusableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi est-elle inexploitable ?'**
  String get annotUnusableTitle;

  /// No description provided for @annotUnusableBlurry.
  ///
  /// In fr, this message translates to:
  /// **'Floue'**
  String get annotUnusableBlurry;

  /// No description provided for @annotUnusableNoFood.
  ///
  /// In fr, this message translates to:
  /// **'Pas de nourriture'**
  String get annotUnusableNoFood;

  /// No description provided for @annotUnusableAmbiguous.
  ///
  /// In fr, this message translates to:
  /// **'Plusieurs plats mélangés'**
  String get annotUnusableAmbiguous;

  /// No description provided for @annotCorrectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'C\'est plutôt…'**
  String get annotCorrectionTitle;

  /// No description provided for @annotCorrectionAi.
  ///
  /// In fr, this message translates to:
  /// **'Autres idées de l\'IA'**
  String get annotCorrectionAi;

  /// No description provided for @annotCorrectionFamilies.
  ///
  /// In fr, this message translates to:
  /// **'Par famille'**
  String get annotCorrectionFamilies;

  /// No description provided for @annotCorrectionSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Valider : {dish}'**
  String annotCorrectionSubmit(String dish);

  /// No description provided for @annotCorrectionPick.
  ///
  /// In fr, this message translates to:
  /// **'Choisis un plat'**
  String get annotCorrectionPick;

  /// No description provided for @annotCorrectionEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun autre plat connu dans ton pays pour l\'instant.'**
  String get annotCorrectionEmpty;

  /// No description provided for @annotFamilySauce.
  ///
  /// In fr, this message translates to:
  /// **'Sauces'**
  String get annotFamilySauce;

  /// No description provided for @annotFamilyGrill.
  ///
  /// In fr, this message translates to:
  /// **'Grillades'**
  String get annotFamilyGrill;

  /// No description provided for @annotFamilyStarch.
  ///
  /// In fr, this message translates to:
  /// **'Féculents'**
  String get annotFamilyStarch;

  /// No description provided for @annotFamilyFritter.
  ///
  /// In fr, this message translates to:
  /// **'Beignets'**
  String get annotFamilyFritter;

  /// No description provided for @annotFamilySoup.
  ///
  /// In fr, this message translates to:
  /// **'Soupes'**
  String get annotFamilySoup;

  /// No description provided for @annotFamilyStreet.
  ///
  /// In fr, this message translates to:
  /// **'Plats de rue'**
  String get annotFamilyStreet;

  /// No description provided for @annotFamilyOther.
  ///
  /// In fr, this message translates to:
  /// **'Autres'**
  String get annotFamilyOther;

  /// No description provided for @annotDoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Série terminée'**
  String get annotDoneTitle;

  /// No description provided for @annotDoneBody.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one {{count} avis envoyé} other {{count} avis envoyés}}. Merci !'**
  String annotDoneBody(int count);

  /// No description provided for @annotDoneAgain.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get annotDoneAgain;

  /// No description provided for @annotDoneHome.
  ///
  /// In fr, this message translates to:
  /// **'Retour aux tâches'**
  String get annotDoneHome;

  /// No description provided for @annotMeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Moi'**
  String get annotMeTitle;

  /// No description provided for @annotMeStatusActive.
  ///
  /// In fr, this message translates to:
  /// **'Compte actif'**
  String get annotMeStatusActive;

  /// No description provided for @annotMeStatusSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Compte suspendu'**
  String get annotMeStatusSuspended;

  /// No description provided for @annotMeSince.
  ///
  /// In fr, this message translates to:
  /// **'Annotateur depuis le {date}'**
  String annotMeSince(String date);

  /// No description provided for @annotMeLogout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get annotMeLogout;

  /// No description provided for @annotNavTasks.
  ///
  /// In fr, this message translates to:
  /// **'Tâches'**
  String get annotNavTasks;

  /// No description provided for @annotNavMe.
  ///
  /// In fr, this message translates to:
  /// **'Moi'**
  String get annotNavMe;

  /// No description provided for @annotErrorNotAnnotator.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte n\'est pas annotateur.'**
  String get annotErrorNotAnnotator;

  /// No description provided for @annotErrorCardGone.
  ///
  /// In fr, this message translates to:
  /// **'Cette carte a déjà été tranchée. Passons à la suivante.'**
  String get annotErrorCardGone;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'ja',
    'pt',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

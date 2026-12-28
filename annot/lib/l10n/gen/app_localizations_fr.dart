// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get commonActionContinue => 'Continuer';

  @override
  String get commonActionBack => 'Retour';

  @override
  String get commonActionCancel => 'Annuler';

  @override
  String get commonActionSave => 'Enregistrer';

  @override
  String get commonActionDelete => 'Supprimer';

  @override
  String get commonActionRetry => 'Réessayer';

  @override
  String get commonActionClose => 'Fermer';

  @override
  String get commonActionConfirm => 'Confirmer';

  @override
  String get commonStateLoading => 'Chargement…';

  @override
  String get commonStateOffline =>
      'Pas de connexion. Tes données seront envoyées au retour du réseau.';

  @override
  String get commonStatePendingSync => 'En cours de calcul';

  @override
  String get commonStateEmpty => 'Rien pour l\'instant';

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
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get commonPlusName => 'Omeo Plus';

  @override
  String get commonPlusDiscover => 'Découvrir Omeo Plus';

  @override
  String get commonActionView => 'Voir';

  @override
  String get errorsValidationError => 'Certaines informations sont invalides.';

  @override
  String get errorsInvalidCredentials => 'Email ou mot de passe incorrect.';

  @override
  String get errorsTokenExpired => 'Ta session a expiré. Reconnecte-toi.';

  @override
  String get errorsNotAuthenticated => 'Connecte-toi pour continuer.';

  @override
  String get errorsPlanRequired =>
      'Cette fonctionnalité fait partie d\'Omeo Plus.';

  @override
  String errorsQuotaExceeded(String resetsAt) {
    return 'Tu as atteint ta limite. Elle se réinitialise $resetsAt.';
  }

  @override
  String get errorsEmailNotVerified => 'Vérifie ton email pour continuer.';

  @override
  String get errorsAccountSuspended =>
      'Ton compte est suspendu. Contacte le support.';

  @override
  String get errorsUpgradeRequired =>
      'Une nouvelle version d\'Omeo est nécessaire.';

  @override
  String get errorsRateLimited =>
      'Trop de tentatives. Réessaie dans quelques instants.';

  @override
  String get errorsAnalysisRejected =>
      'Impossible de reconnaître le plat. Essaie avec une photo plus nette.';

  @override
  String get errorsServerError =>
      'Un problème est survenu de notre côté. Réessaie.';

  @override
  String get errorsStepUpRequired =>
      'Saisis ton code d\'authentification pour confirmer.';

  @override
  String get errorsSelfApprovalForbidden =>
      'Une autre personne doit valider cette action.';

  @override
  String get errorsConflict =>
      'Cette action n\'est pas possible dans l\'état actuel de ton compte.';

  @override
  String get errorsNotFound => 'Introuvable.';

  @override
  String get errorsForbidden => 'Tu n\'as pas accès à cette action.';

  @override
  String get errorsMfaRequired =>
      'Ce compte se connecte uniquement depuis l\'espace d\'administration.';

  @override
  String get errorsCaptchaFailed =>
      'La vérification anti-robot a échoué. Réessaie.';

  @override
  String get errorsNetworkError =>
      'Impossible de joindre nos serveurs. Vérifie ta connexion et réessaie.';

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
  String get annotLoginTitle =>
      'Vérifie les repas, gagne à chaque bonne réponse';

  @override
  String get annotLoginSubtitle => 'Connecte-toi avec ton compte Omeo.';

  @override
  String get annotLoginEmail => 'Email';

  @override
  String get annotLoginPassword => 'Mot de passe';

  @override
  String get annotLoginSubmit => 'Se connecter';

  @override
  String get annotLoginMfaUnsupported =>
      'Ce compte demande une double authentification : utilise un compte annotateur.';

  @override
  String get annotLoginShowPassword => 'Afficher le mot de passe';

  @override
  String get annotLoginHidePassword => 'Masquer le mot de passe';

  @override
  String get annotInviteTitle => 'Ton code d\'invitation';

  @override
  String get annotInviteSubtitle =>
      'L\'équipe Omeo t\'a remis un code de 10 caractères. Il te rattache à ton pays.';

  @override
  String get annotInviteField => 'Code';

  @override
  String get annotInviteSubmit => 'Valider';

  @override
  String get annotInviteInvalid => 'Code invalide ou expiré.';

  @override
  String get annotInviteLogout => 'Changer de compte';

  @override
  String get annotHomeTitle => 'Tâches';

  @override
  String annotHomeCountry(String country) {
    return 'Pays : $country';
  }

  @override
  String get annotHomeRewardRule =>
      '0,02 \$ par réponse correcte, payés chaque semaine';

  @override
  String get annotHomeVerifyTitle => 'Vérifier le plat reconnu';

  @override
  String get annotHomeVerifyBody => 'Une photo, une question, une réponse';

  @override
  String get annotHomeStart => 'Commencer';

  @override
  String get annotHomeEmpty =>
      'Aucune carte pour l\'instant. Reviens un peu plus tard.';

  @override
  String get annotHomeRefresh => 'Actualiser';

  @override
  String annotCardProgress(String current, String total) {
    return 'Carte $current sur $total';
  }

  @override
  String get annotCardQuestionLabel => 'Question';

  @override
  String annotCardQuestion(String dish) {
    return 'Ce plat est-il : $dish ?';
  }

  @override
  String annotCardConfidence(String percent) {
    return 'Confiance de l\'IA : $percent %';
  }

  @override
  String get annotCardZoomHint => 'Pince pour zoomer';

  @override
  String get annotCardYes => 'Oui, c\'est bien ça';

  @override
  String get annotCardNo => 'Non, c\'est un autre plat';

  @override
  String get annotCardSkip => 'Je ne sais pas';

  @override
  String get annotCardUnusable => 'Photo inexploitable';

  @override
  String get annotCardSubmit => 'Valider et suivante';

  @override
  String get annotCardQuit => 'Quitter';

  @override
  String get annotCardSent => 'Avis envoyé';

  @override
  String get annotCardUndo => 'Annuler';

  @override
  String get annotCardPhotoError => 'Photo indisponible';

  @override
  String get annotUnusableTitle => 'Pourquoi est-elle inexploitable ?';

  @override
  String get annotUnusableBlurry => 'Floue';

  @override
  String get annotUnusableNoFood => 'Pas de nourriture';

  @override
  String get annotUnusableAmbiguous => 'Plusieurs plats mélangés';

  @override
  String get annotCorrectionTitle => 'C\'est plutôt…';

  @override
  String get annotCorrectionAi => 'Autres idées de l\'IA';

  @override
  String get annotCorrectionFamilies => 'Par famille';

  @override
  String annotCorrectionSubmit(String dish) {
    return 'Valider : $dish';
  }

  @override
  String get annotCorrectionPick => 'Choisis un plat';

  @override
  String get annotCorrectionEmpty =>
      'Aucun autre plat connu dans ton pays pour l\'instant.';

  @override
  String get annotFamilySauce => 'Sauces';

  @override
  String get annotFamilyGrill => 'Grillades';

  @override
  String get annotFamilyStarch => 'Féculents';

  @override
  String get annotFamilyFritter => 'Beignets';

  @override
  String get annotFamilySoup => 'Soupes';

  @override
  String get annotFamilyStreet => 'Plats de rue';

  @override
  String get annotFamilyOther => 'Autres';

  @override
  String get annotDoneTitle => 'Série terminée';

  @override
  String annotDoneBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis envoyés',
      one: '$count avis envoyé',
    );
    return '$_temp0. Merci !';
  }

  @override
  String get annotDoneAgain => 'Continuer';

  @override
  String get annotDoneHome => 'Retour aux tâches';

  @override
  String get annotMeTitle => 'Moi';

  @override
  String get annotMeStatusActive => 'Compte actif';

  @override
  String get annotMeStatusSuspended => 'Compte suspendu';

  @override
  String annotMeSince(String date) {
    return 'Annotateur depuis le $date';
  }

  @override
  String get annotMeLogout => 'Se déconnecter';

  @override
  String get annotNavTasks => 'Tâches';

  @override
  String get annotNavMe => 'Moi';

  @override
  String get annotErrorNotAnnotator => 'Ce compte n\'est pas annotateur.';

  @override
  String get annotErrorCardGone =>
      'Cette carte a déjà été tranchée. Passons à la suivante.';
}

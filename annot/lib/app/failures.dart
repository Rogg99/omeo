import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_client/api_failure.dart';

/// Message affichable pour une erreur de l'API, choisi par son code
/// (jamais par son texte).
String failureMessage(AppLocalizations l10n, Object error) {
  if (error is! ApiFailure) return l10n.errorsServerError;
  return switch (error.code) {
    'network' || 'timeout' => l10n.errorsNetworkError,
    'invalid_credentials' => l10n.errorsInvalidCredentials,
    'account_suspended' => l10n.errorsAccountSuspended,
    'rate_limited' => l10n.errorsRateLimited,
    'not_annotator' => l10n.annotErrorNotAnnotator,
    'mfa_required' => l10n.annotLoginMfaUnsupported,
    'validation_error' => l10n.errorsValidationError,
    _ => l10n.errorsServerError,
  };
}

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:omeo/app/bootstrap.dart';
import 'package:omeo_api/omeo_api.dart';

/// Jeton d'identité renvoyé par Google ou Apple, vérifié par l'API.
typedef SocialCredential = ({String idToken, String? nonce});

/// Connexion native Google / Apple, derrière une interface : le flavor mock
/// en fournit une fausse.
abstract interface class SocialSignIn {
  /// Fournisseurs utilisables sur cet appareil.
  Set<SocialAuthRequestProviderEnum> get available;

  /// `null` si l'utilisateur annule.
  Future<SocialCredential?> signIn(SocialAuthRequestProviderEnum provider);
}

/// Connexion Google native (Android). Apple n'est pas encore proposé.
final class GoogleSocialSignIn implements SocialSignIn {
  GoogleSocialSignIn(String serverClientId)
    : _google = GoogleSignIn(
        serverClientId: serverClientId,
        scopes: const ['email'],
      );

  final GoogleSignIn _google;

  @override
  Set<SocialAuthRequestProviderEnum> get available => const {
    SocialAuthRequestProviderEnum.google,
  };

  @override
  Future<SocialCredential?> signIn(
    SocialAuthRequestProviderEnum provider,
  ) async {
    if (provider != SocialAuthRequestProviderEnum.google) return null;
    // Toujours proposer le choix du compte, même après une connexion.
    await _google.signOut();
    final account = await _google.signIn();
    if (account == null) return null;
    final idToken = (await account.authentication).idToken;
    if (idToken == null) {
      throw StateError("Google n'a pas renvoyé de jeton d'identité.");
    }
    return (idToken: idToken, nonce: null);
  }
}

/// Connexion sociale de l'appareil. `null` sans client Google configuré
/// (GOOGLE_SERVER_CLIENT_ID) ou hors Android : les boutons sont masqués.
final socialSignInProvider = Provider<SocialSignIn?>((ref) {
  final clientId = ref.watch(appConfigProvider).googleServerClientId;
  if (clientId.isEmpty || defaultTargetPlatform != TargetPlatform.android) {
    return null;
  }
  return GoogleSocialSignIn(clientId);
});

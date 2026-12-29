import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo_annot/app/config.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_client.dart';
import 'package:omeo_client/global_errors.dart';
import 'package:omeo_client/token_store.dart';

/// Valeurs lues au démarrage (main.dart), surchargées dans le ProviderScope.
final configProvider = Provider<AnnotConfig>(
  (ref) => throw StateError('configProvider doit être surchargé.'),
);
final deviceTimezoneProvider = Provider<String>((ref) => 'UTC');
final clientIdProvider = Provider<String>((ref) => 'annot/0.0.0');

/// Jetons dans le trousseau iOS ou le Keystore Android.
final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());

/// Erreurs globales (déconnexion, limite de débit…).
final globalErrorsProvider = Provider<GlobalErrorBus>((ref) {
  final bus = GlobalErrorBus();
  ref.onDispose(bus.dispose);
  return bus;
});

/// Client de l'API avec les intercepteurs partagés (omeo_client).
final apiProvider = Provider<OmeoApi>((ref) {
  final config = ref.watch(configProvider);
  return buildApiClient(
    options: (
      baseUrl: config.apiBaseUrl,
      clientId: ref.watch(clientIdProvider),
      languageTag: () =>
          WidgetsBinding.instance.platformDispatcher.locale.toLanguageTag(),
      timezone: () => ref.read(deviceTimezoneProvider),
      pinTls: config.pinTls,
      log: kDebugMode ? debugPrint : null,
    ),
    tokens: ref.watch(tokenStoreProvider),
    errors: ref.watch(globalErrorsProvider),
  );
});

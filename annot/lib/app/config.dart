/// Environnement d'exécution, fixé à la compilation
/// (`--dart-define-from-file=config/<flavor>.json`).
enum Flavor { dev, staging, prod }

/// Configuration immuable de l'app, lue une seule fois au démarrage.
final class AnnotConfig {
  const AnnotConfig({required this.flavor, required this.apiBaseUrl});

  factory AnnotConfig.fromEnvironment() {
    const flavorName = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
    const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
    return AnnotConfig(
      flavor: Flavor.values.byName(flavorName),
      apiBaseUrl: apiBaseUrl,
    );
  }

  final Flavor flavor;
  final String apiBaseUrl;

  /// Épinglage TLS sur les autorités racines de l'API : staging et production.
  bool get pinTls => flavor != Flavor.dev;

  /// Refuse de démarrer une configuration dangereuse (HTTPS hors dev).
  void validate() {
    if (apiBaseUrl.isEmpty) {
      throw StateError('API_BASE_URL manquant pour le flavor ${flavor.name}.');
    }
    if (flavor != Flavor.dev && !apiBaseUrl.startsWith('https://')) {
      throw StateError('Flavor ${flavor.name} : HTTPS obligatoire.');
    }
  }
}

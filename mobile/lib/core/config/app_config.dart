/// Environnement d'exécution, fixé à la compilation (--dart-define-from-file).
enum Flavor { mock, dev, staging, prod }

/// Source des données des dépôts : simulée en mémoire ou API réelle.
enum DataSource { mock, api }

/// Configuration immuable de l'app, lue une seule fois au démarrage.
final class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.dataSource,
    required this.apiBaseUrl,
    this.iosAppStoreId = '',
    this.googleServerClientId = '',
  });

  /// Lit les valeurs passées par --dart-define ou --dart-define-from-file.
  factory AppConfig.fromEnvironment() {
    const flavorName = String.fromEnvironment('FLAVOR', defaultValue: 'mock');
    const dataSourceName = String.fromEnvironment(
      'DATA_SOURCE',
      defaultValue: 'mock',
    );
    const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
    const iosAppStoreId = String.fromEnvironment('IOS_APP_STORE_ID');
    const googleServerClientId = String.fromEnvironment(
      'GOOGLE_SERVER_CLIENT_ID',
    );
    return AppConfig(
      flavor: Flavor.values.byName(flavorName),
      dataSource: DataSource.values.byName(dataSourceName),
      apiBaseUrl: apiBaseUrl,
      // Valeur lue à la compilation, vide par défaut.
      // ignore: avoid_redundant_argument_values
      iosAppStoreId: iosAppStoreId,
      // Valeur lue à la compilation, vide par défaut.
      // ignore: avoid_redundant_argument_values
      googleServerClientId: googleServerClientId,
    );
  }

  final Flavor flavor;
  final DataSource dataSource;
  final String apiBaseUrl;

  /// Épinglage TLS sur les autorités racines de l'API : en staging et en
  /// production.
  bool get pinTls => flavor == Flavor.staging || flavor == Flavor.prod;

  /// Identifiant App Store (lien de mise à jour sur iOS).
  final String iosAppStoreId;

  /// Client OAuth « Web » de Google : audience du jeton d'identité que
  /// l'API vérifie. Vide : connexion Google masquée.
  final String googleServerClientId;

  /// Site public : support, pages légales, liens d'invitation.
  static const websiteUrl = 'https://my-omeo.app';

  /// Refuse de démarrer une configuration dangereuse : en staging et en
  /// production, l'API est en HTTPS (l'épinglage TLS s'y applique).
  void validate() {
    if (flavor == Flavor.mock) return;
    if (apiBaseUrl.isEmpty) {
      throw StateError('API_BASE_URL manquant pour le flavor ${flavor.name}.');
    }
    if (flavor == Flavor.dev) return;
    if (!apiBaseUrl.startsWith('https://')) {
      throw StateError('Flavor ${flavor.name} : HTTPS obligatoire.');
    }
  }

  /// Le panneau de développement n'existe qu'en mock et en dev.
  bool get devToolsEnabled => flavor == Flavor.mock || flavor == Flavor.dev;
}

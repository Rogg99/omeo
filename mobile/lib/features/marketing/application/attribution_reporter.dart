import 'package:android_play_install_referrer/android_play_install_referrer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:omeo/features/marketing/data/marketing_repository.dart';
import 'package:omeo_api/omeo_api.dart' show AttributionInput;

/// Origine de l'installation lue dans le référent Google Play
/// (`utm_source=…&utm_campaign=…&link=…`). Champs vides : `null`.
@visibleForTesting
AttributionInput? attributionFromReferrer(String? referrer) {
  if (referrer == null || referrer.trim().isEmpty) return null;
  final Map<String, String> query;
  try {
    query = Uri.splitQueryString(referrer.trim());
  } on FormatException {
    return null;
  }
  String? field(String key, int max) {
    final value = query[key]?.trim();
    if (value == null || value.isEmpty) return null;
    return value.length > max ? value.substring(0, max) : value;
  }

  final input = AttributionInput(
    utmSource: field('utm_source', 64),
    utmMedium: field('utm_medium', 64),
    utmCampaign: field('utm_campaign', 120),
    link: field('link', 32),
    referrer: 'google_play',
  );
  return input.utmSource == null && input.link == null ? null : input;
}

/// Envoie l'origine de l'installation une seule fois, après la première
/// connexion. Sans référent ou hors Android, rien n'est envoyé ; un échec
/// est retenté au lancement suivant.
class AttributionReporter {
  AttributionReporter(this._ref, {FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final Ref _ref;
  final FlutterSecureStorage _storage;
  bool _running = false;

  static const _sentKey = 'marketing.attribution_sent';

  Future<void> reportOnce() async {
    if (_running || defaultTargetPlatform != TargetPlatform.android) return;
    _running = true;
    try {
      if (await _storage.read(key: _sentKey) != null) return;
      final details = await AndroidPlayInstallReferrer.installReferrer;
      final input = attributionFromReferrer(details.installReferrer);
      if (input != null) {
        await _ref.read(marketingRepositoryProvider).recordAttribution(input);
      }
      await _storage.write(key: _sentKey, value: '1');
    } on Object {
      // Service Play absent, réseau ou API indisponibles : nouvel essai au
      // prochain lancement, sans gêner l'utilisateur.
    } finally {
      _running = false;
    }
  }
}

final Provider<AttributionReporter> attributionReporterProvider = Provider(
  AttributionReporter.new,
);

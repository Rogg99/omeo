import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/features/auth/data/local_store.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

const _installIdKey = 'omeo.install_id';

/// Identifiant aléatoire de cette installation, gardé hors du compte : il
/// survit à la déconnexion, pas à une réinstallation. Jamais envoyé en clair.
Future<String> _installId(LocalStore store) async {
  final existing = await store.read(_installIdKey);
  if (existing != null && existing.isNotEmpty) return existing;
  final created = const Uuid().v4();
  await store.write(_installIdKey, created);
  return created;
}

String _capitalized(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// « Samsung SM-A515F », « Google Pixel 8 », « iPhone 15 Pro ».
Future<(String name, DeviceInfoPlatformEnum platform)> _model() async {
  final info = DeviceInfoPlugin();
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
      final i = await info.iosInfo;
      return (i.modelName, DeviceInfoPlatformEnum.ios);
    case TargetPlatform.android:
      final a = await info.androidInfo;
      final brand = _capitalized(a.manufacturer.trim());
      final model = a.model.trim();
      final name = model.toLowerCase().startsWith(brand.toLowerCase())
          ? model
          : '$brand $model'.trim();
      return (name, DeviceInfoPlatformEnum.android);
    case TargetPlatform.fuchsia:
    case TargetPlatform.linux:
    case TargetPlatform.macOS:
    case TargetPlatform.windows:
      return (defaultTargetPlatform.name, DeviceInfoPlatformEnum.android);
  }
}

/// Appareil joint à la connexion et à l'inscription : son nom s'affiche dans
/// « Appareils connectés », et l'empreinte (SHA-256 de l'identifiant
/// d'installation) permet à l'API de remplacer l'ancienne session du même
/// appareil au lieu d'en ajouter une.
Future<DeviceInfo> readLoginDevice(LocalStore store) async {
  final (name, platform) = await _model();
  final package = await PackageInfo.fromPlatform();
  final id = await _installId(store);
  return DeviceInfo(
    name: name.length > 80 ? name.substring(0, 80) : name,
    platform: platform,
    appVersion: package.version,
    fingerprint: sha256.convert(utf8.encode('omeo:$id')).toString(),
  );
}

final loginDeviceProvider = FutureProvider<DeviceInfo>(
  (ref) => readLoginDevice(ref.watch(localStoreProvider)),
);

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Version de l'app et du téléphone, affichées dans les paramètres (PRF-06)
/// et jointes aux demandes de support (SUP-02).
typedef DeviceDetails = ({
  String appVersion,
  String build,
  String os,
  String device,
});

Future<DeviceDetails> _readDetails() async {
  final package = await PackageInfo.fromPlatform();
  final info = DeviceInfoPlugin();
  final (String os, String device) = switch (defaultTargetPlatform) {
    TargetPlatform.android => await info.androidInfo.then(
      (a) => ('Android ${a.version.release}', a.model),
    ),
    TargetPlatform.iOS => await info.iosInfo.then(
      (i) => ('iOS ${i.systemVersion}', i.modelName),
    ),
    final other => (other.name, other.name),
  };
  return (
    appVersion: package.version,
    build: package.buildNumber,
    os: os,
    device: device,
  );
}

final FutureProvider<DeviceDetails> deviceDetailsProvider = FutureProvider(
  (ref) => _readDetails(),
);

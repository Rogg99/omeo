import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:omeo_annot/app/app.dart';
import 'package:omeo_annot/app/config.dart';
import 'package:omeo_annot/app/providers.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AnnotConfig.fromEnvironment()..validate();
  final timezone = await FlutterTimezone.getLocalTimezone();
  final package = await PackageInfo.fromPlatform();

  // Jamais de données d'annotateur dans les journaux : type d'erreur
  // seulement, hors production.
  FlutterError.onError = (details) {
    if (config.flavor != Flavor.prod) FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) debugPrint('Erreur non gérée : ${error.runtimeType}');
    return true;
  };

  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        configProvider.overrideWithValue(config),
        deviceTimezoneProvider.overrideWithValue(timezone.identifier),
        clientIdProvider.overrideWithValue(
          'annot/${package.version} (${defaultTargetPlatform.name})',
        ),
      ],
      child: const AnnotApp(),
    ),
  );
}

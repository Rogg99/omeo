@Tags(['screenshots'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/app/app.dart';
import 'package:omeo/app/bootstrap.dart';
import 'package:omeo/app/router.dart';
import 'package:omeo/core/config/app_config.dart';
import 'package:omeo/core/offline/offline_queue.dart';
import 'package:omeo/core/offline/offline_store.dart';
import 'package:omeo/features/auth/application/session.dart';
import 'package:omeo/features/profile/application/app_settings.dart';
import 'package:omeo/mock/auth_mock.dart';
import 'package:omeo/mock/fixtures/auth_fixtures.dart';
import 'package:omeo/mock/fixtures/mock_media.dart';
import 'package:omeo/mock/mock_overrides.dart';
import 'package:omeo_api/omeo_api.dart' show Me;

/// Captures de la fiche Google Play : l'app réelle, en mode mock, sur un
/// écran Android 1080 × 1920. Écrit dans `playstore/raw/<langue>/<écran>.png`,
/// que playstore/scripts/build-media.mjs habille ensuite.
///
///   PLAY_SCREENSHOTS=1 fvm flutter test test/store --tags screenshots
const _languages = {'en': 'en-US', 'fr': 'fr-FR'};

/// Écrans dont le contenu simulé existe en anglais (voir mock_language.dart).
const _english = {'home', 'journal', 'progress', 'sport', 'balance'};

/// Écran de la fiche → route de l'app.
const _screens = {
  'home': '/',
  'journal': '/journal',
  'progress': '/progress',
  'sport': '/sport',
  'balance': '/sport/week',
  'challenges': '/challenges',
  'recipes': '/recipes',
  'programs': '/programs',
};

const _dpr = 2.625;
const _logical = Size(1080 / _dpr, 1920 / _dpr);
// Barre d'état Android dessinée par le script (24 dp).
const _statusBar = 24.0;

final _enabled = Platform.environment['PLAY_SCREENSHOTS'] == '1';

/// Met en cache, à l'adresse de chaque photo simulée, l'image du site.
Future<void> _cachePhotos() async {
  for (final file in Directory('../web/public/images').listSync()) {
    final name = file.uri.pathSegments.last.split('.').first;
    final Object? url;
    try {
      url = mockPhoto(name)['url'];
    } on Object {
      continue; // Image du site sans photo simulée.
    }
    final bytes = (file as File).readAsBytesSync();
    final memory = MemoryImage(bytes);
    PaintingBinding.instance.imageCache.putIfAbsent(
      NetworkImage(url! as String),
      () => memory.loadImage(
        memory,
        PaintingBinding.instance.instantiateImageCodecWithSize,
      ),
    );
  }
}

void main() {
  for (final MapEntry(key: lang, value: folder) in _languages.entries) {
    testWidgets(
      'captures Play Store ($folder)',
      skip: !_enabled,
      (tester) async {
        tester.view
          ..physicalSize = const Size(1080, 1920)
          ..devicePixelRatio = _dpr;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.localesTestValue = [Locale(lang)];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        final container = ProviderContainer(
          retry: (_, _) => null,
          overrides: [
            appConfigProvider.overrideWithValue(
              const AppConfig(
                flavor: Flavor.mock,
                dataSource: DataSource.mock,
                apiBaseUrl: '',
              ),
            ),
            ...mockOverrides(),
            offlineStoreProvider.overrideWithValue(MemoryOfflineStore()),
          ],
        );
        addTearDown(container.dispose);
        final backend = container.read(mockBackendProvider)
          ..latency = Duration.zero
          ..language = lang;
        final me = Me.fromJson(meJson(firstName: 'Oumar'));
        backend.state[meStateKey] = me;
        await container.read(appSettingsProvider.notifier).setLanguage(lang);
        await container.read(sessionProvider.notifier).signIn(authResult(me));

        final boundary = GlobalKey();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: RepaintBoundary(
              key: boundary,
              child: const MediaQuery(
                data: MediaQueryData(
                  size: _logical,
                  devicePixelRatio: _dpr,
                  padding: EdgeInsets.only(top: _statusBar),
                  viewPadding: EdgeInsets.only(top: _statusBar),
                  disableAnimations: true,
                ),
                child: OmeoApp(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        // Photos simulées : servies depuis les images du site, sans réseau.
        await tester.runAsync(_cachePhotos);

        final out = Directory('../playstore/raw/$folder');
        if (out.existsSync()) out.deleteSync(recursive: true);
        out.createSync(recursive: true);
        final router = container.read(routerProvider);
        for (final MapEntry(key: name, value: path) in _screens.entries) {
          if (lang == 'en' && !_english.contains(name)) continue;
          router.go(path);
          await tester.pumpAndSettle();
          // Laisse les photos arriver du réseau, puis les décode.
          for (var i = 0; i < 6; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 700)),
            );
            await tester.pump();
          }
          await tester.pumpAndSettle();
          await tester.runAsync(() async {
            final render =
                boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await render.toImage(pixelRatio: _dpr);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            File(
              '${out.path}/$name.png',
            ).writeAsBytesSync(bytes!.buffer.asUint8List());
          });
        }
        // Démonte l'app : plus aucun minuteur en attente à la fin du test.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(minutes: 1));
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  }
}

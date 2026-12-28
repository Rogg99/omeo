import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/app/providers.dart';
import 'package:omeo_annot/features/field/field_photo_screen.dart';
import 'package:omeo_annot/features/home/me_screen.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image, Locale;
import 'package:omeo_client/api_failure.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';

import 'helpers/fakes.dart';

// Plus petit JPEG valide (1 × 1 px) : Image.memory doit pouvoir le décoder.
final _jpeg = Uint8List.fromList(const [
  0xFF, 0xD8, 0xFF, 0xDB, 0x00, 0x43, 0x00, 0x03, 0x02, 0x02, 0x02, 0x02, //
  0x02, 0x03, 0x02, 0x02, 0x02, 0x03, 0x03, 0x03, 0x03, 0x04, 0x06, 0x04,
  0x04, 0x04, 0x04, 0x04, 0x08, 0x06, 0x06, 0x05, 0x06, 0x09, 0x08, 0x0A,
  0x0A, 0x09, 0x08, 0x09, 0x09, 0x0A, 0x0C, 0x0F, 0x0C, 0x0A, 0x0B, 0x0E,
  0x0B, 0x09, 0x09, 0x0D, 0x11, 0x0D, 0x0E, 0x0F, 0x10, 0x10, 0x11, 0x10,
  0x0A, 0x0C, 0x12, 0x13, 0x12, 0x10, 0x13, 0x0F, 0x10, 0x10, 0x10, 0xFF,
  0xC9, 0x00, 0x0B, 0x08, 0x00, 0x01, 0x00, 0x01, 0x01, 0x01, 0x11, 0x00,
  0xFF, 0xCC, 0x00, 0x06, 0x00, 0x10, 0x10, 0x05, 0xFF, 0xDA, 0x00, 0x08,
  0x01, 0x01, 0x00, 0x00, 0x3F, 0x00, 0xD2, 0xCF, 0x20, 0xFF, 0xD9,
]);

void main() {
  late FakeAnnotRepository repo;

  setUp(() => repo = FakeAnnotRepository());

  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('accueil')),
        GoRoute(
          path: '/start',
          builder: (_, _) => Scaffold(body: screen),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          annotRepositoryProvider.overrideWithValue(repo),
          sessionProvider.overrideWith(FakeSession.new),
          deviceTimezoneProvider.overrideWithValue('Africa/Douala'),
          photoPickerProvider.overrideWithValue((_) async => _jpeg),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('fr'),
          theme: OmeoTheme.light(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/start'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  // Le bouton tourne pendant que la boîte de consentement est ouverte :
  // pumpAndSettle ne rendrait jamais la main.
  Future<void> tapUntilDialog(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('Moi : progression dans le fuseau du téléphone', (tester) async {
    await pump(tester, const MeScreen());
    expect(repo.statsTimezones, ['Africa/Douala']);
    expect(find.text("Aujourd'hui : 12 sur 30 avis"), findsOneWidget);
    expect(find.text("4 jours d'affilée"), findsOneWidget);
    expect(
      find.text('2 de tes corrections sont devenues des règles cette semaine'),
      findsOneWidget,
    );
    expect(find.text('Ndolé'), findsOneWidget); // plat maîtrisé
    expect(find.text('Eru · 3 erreurs'), findsOneWidget);
    expect(find.text('Tu es 2 sur 9'), findsOneWidget);
    expect(find.text('Awa N. (Toi)'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Photographier mon repas'), 300);
    expect(find.text('Photographier mon repas'), findsOneWidget);
  });

  group('Photo de terrain', () {
    Future<void> fill(WidgetTester tester) async {
      await pump(tester, const FieldPhotoScreen());
      await tap(tester, 'Prendre la photo');
      await tap(tester, 'Choisis le plat');
      await tap(tester, 'Okok');
      await tap(tester, 'Petite');
    }

    testWidgets('envoi sans texte libre', (tester) async {
      await fill(tester);
      await tap(tester, 'Envoyer');
      expect(repo.fieldPhotos.single.$1, 'okok');
      expect(repo.fieldPhotos.single.$2, AnnotationPortion.small);
      expect(find.text('accueil'), findsOneWidget); // écran refermé
    });

    testWidgets('demande le consentement une fois, puis renvoie', (
      tester,
    ) async {
      repo.fieldFailures.add(
        const ProblemFailure(status: 409, code: 'photo_consent_required'),
      );
      await fill(tester);
      await tapUntilDialog(tester, 'Envoyer');
      expect(find.text('Conserver tes photos ?'), findsOneWidget);
      await tap(tester, "J'accepte");
      expect(repo.consentGrants, 1);
      expect(repo.fieldPhotos, hasLength(1));
    });

    testWidgets('refus du consentement : rien ne part', (tester) async {
      repo.fieldFailures.add(
        const ProblemFailure(status: 409, code: 'photo_consent_required'),
      );
      await fill(tester);
      await tapUntilDialog(tester, 'Envoyer');
      await tap(tester, 'Non merci');
      expect(repo.consentGrants, 0);
      expect(repo.fieldPhotos, isEmpty);
      expect(find.text('Envoyer'), findsOneWidget);
    });

    testWidgets('limite du jour atteinte', (tester) async {
      repo.fieldFailures.add(
        const ProblemFailure(status: 409, code: 'field_photo_limit'),
      );
      await fill(tester);
      await tap(tester, 'Envoyer');
      expect(
        find.text("Tu as atteint la limite de photos pour aujourd'hui."),
        findsOneWidget,
      );
    });
  });
}

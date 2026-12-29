import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/features/payroll/payout_screen.dart';
import 'package:omeo_annot/features/payroll/payroll_card.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image, Locale;
import 'package:omeo_ui/theme/omeo_theme.dart';

import 'helpers/fakes.dart';

void main() {
  late FakeAnnotRepository repo;

  setUp(() => repo = FakeAnnotRepository());

  Future<GoRouter> pump(WidgetTester tester, Widget screen) async {
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('accueil')),
        GoRoute(path: '/today', builder: (_, _) => const Text('tâches')),
        GoRoute(path: '/start', builder: (_, _) => Scaffold(body: screen)),
        GoRoute(path: '/payout', builder: (_, _) => const PayoutScreen()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          annotRepositoryProvider.overrideWithValue(repo),
          sessionProvider.overrideWith(FakeSession.new),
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
    return router;
  }

  testWidgets('profil : opérateur, numéro, puis code SMS', (tester) async {
    repo
      ..profile = annotatorProfile(payoutReady: false)
      ..payoutValue = AnnotatorPayoutMethod(
        country: 'CM',
        operators: const ['mtn_momo', 'orange_money'],
        operator_: null,
        phoneMasked: null,
        holderName: null,
        legalName: null,
        verified: false,
        pendingVerification: false,
      );
    await pump(tester, const PayoutScreen());
    await tester.tap(find.text('Orange Money'));
    await tester.enterText(find.byType(TextField).at(0), '+237 699 45 68 21');
    await tester.enterText(find.byType(TextField).at(1), 'Awa Ngono');
    await tester.enterText(find.byType(TextField).at(2), 'Awa Ngono');
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('Recevoir le code'));
    await tester.pumpAndSettle();

    final sent = repo.payoutInputs.single;
    expect(sent.operator_, 'orange_money');
    expect(sent.phone, '+237699456821');
    expect(sent.ownerConfirmed, isTrue);
    expect(find.text('Code reçu par SMS'), findsOne);

    await tester.enterText(find.byType(TextField), '000000');
    await tester.tap(find.text('Vérifier'));
    await tester.pumpAndSettle();
    expect(find.text('Code invalide ou expiré'), findsOne);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Vérifier'));
    await tester.pumpAndSettle();
    expect(repo.payoutCodes, ['000000', '123456']);
    expect(find.text('Code reçu par SMS'), findsNothing);
  });

  testWidgets('gains de la semaine, cumul et relevés', (tester) async {
    await pump(tester, const SingleChildScrollView(child: PayrollCard()));
    expect(find.textContaining('34 retours corrects'), findsOne);
    expect(find.textContaining('0,68'), findsWidgets);
    expect(find.textContaining('5 avis en attente'), findsOne);
    expect(find.textContaining('Cumul sous le minimum'), findsOne);
    expect(find.text('À payer'), findsOne);
    expect(find.textContaining('Orange Money'), findsOne);
  });
}

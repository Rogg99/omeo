import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo_annot/features/arbitration/arbitration_screen.dart';
import 'package:omeo_annot/features/home/me_screen.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/features/session/suspended_screen.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image, Locale;
import 'package:omeo_ui/theme/omeo_theme.dart';

import 'helpers/fakes.dart';

void main() {
  late FakeAnnotRepository repo;

  setUp(() => repo = FakeAnnotRepository());

  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          annotRepositoryProvider.overrideWithValue(repo),
          sessionProvider.overrideWith(FakeSession.new),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          theme: OmeoTheme.light(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: screen),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Moi : fiabilité', () {
    testWidgets('score, palier et avis jugés', (tester) async {
      await pump(tester, const MeScreen());
      expect(find.text('91 %'), findsOneWidget);
      expect(find.text('Fiable'), findsOneWidget);
      expect(find.text('42 avis jugés'), findsOneWidget);
      expect(find.text('Tes avis comptent pleinement.'), findsOneWidget);
    });

    testWidgets('en calibrage : avis restants avant le score', (tester) async {
      repo.profile = annotatorProfile(
        tier: AnnotatorTier.calibrating,
        score: null,
      ).rebuildJudged(12);
      await pump(tester, const MeScreen());
      expect(find.text('–'), findsOneWidget);
      expect(find.textContaining('Encore 18 avis jugés'), findsOneWidget);
    });
  });

  group('Arbitrage', () {
    testWidgets('votes côte à côte avec la fiabilité des votants', (
      tester,
    ) async {
      await pump(tester, const ArbitrationScreen());
      expect(find.text("L'IA propose : Ndolé"), findsOneWidget);
      expect(find.text('Eru · 3 votes'), findsOneWidget);
      expect(find.text('Photo inexploitable · 1 vote'), findsOneWidget);
      expect(find.text('92 %'), findsOneWidget);
      expect(find.text('calibrage'), findsOneWidget);
      expect(find.text('74 %'), findsOneWidget);
    });

    testWidgets('retenir une réponse après confirmation', (tester) async {
      await pump(tester, const ArbitrationScreen());
      await tester.tap(find.text('Retenir').first);
      await tester.pumpAndSettle();
      expect(find.text('Retenir « Eru » ?'), findsOneWidget);

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(repo.decisions, isEmpty);

      await tester.tap(find.text('Retenir').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmer'));
      await tester.pumpAndSettle();
      expect(repo.decisions.single.$1, 'd1');
      expect(repo.decisions.single.$2.dishKey, 'eru');
      expect(find.text("Rien à trancher pour l'instant."), findsOneWidget);
    });

    testWidgets('inexploitable : décision sans plat', (tester) async {
      await pump(tester, const ArbitrationScreen());
      await tester.tap(find.text('Retenir').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmer'));
      await tester.pumpAndSettle();
      final input = repo.decisions.single.$2;
      expect(input.decision, AnnotationDecisionInputDecisionEnum.unusable);
      expect(input.dishKey, isNull);
    });
  });

  testWidgets('compte suspendu : écran bloquant', (tester) async {
    await pump(tester, const SuspendedScreen());
    expect(find.text('Compte suspendu'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);
  });
}

extension on Annotator {
  Annotator rebuildJudged(int judged) => Annotator(
    country: country,
    status: status,
    since: since,
    isValidator: isValidator,
    payoutReady: payoutReady,
    reliability: AnnotatorReliability(
      tier: reliability.tier,
      scorePercent: reliability.scorePercent,
      judgedCount: judged,
      calibrationMin: reliability.calibrationMin,
      retrain: null,
    ),
  );
}

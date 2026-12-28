import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo_annot/features/review/offline_store.dart';
import 'package:omeo_annot/features/review/review_controller.dart';
import 'package:omeo_annot/features/review/review_screen.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image, Locale;
import 'package:omeo_ui/theme/omeo_theme.dart';

import 'helpers/fakes.dart';

void main() {
  late FakeAnnotRepository repo;

  setUp(() => repo = FakeAnnotRepository());

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          annotRepositoryProvider.overrideWithValue(repo),
          sessionProvider.overrideWith(FakeSession.new),
          offlineReviewStoreProvider.overrideWithValue(MemoryOfflineStore()),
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
          home: const ReviewScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('affiche la question et la progression', (tester) async {
    await pumpScreen(tester);
    expect(find.text('Ce plat est-il : Ndolé ?'), findsOneWidget);
    expect(find.text('Carte 1 sur 3'), findsOneWidget);
    expect(find.text('Fiable'), findsOneWidget); // pastille du palier
  });

  testWidgets('retour sur une photo de contrôle, puis replié', (tester) async {
    repo.controls['a1'] = AnnotationReviewControl(
      correct: false,
      expected: AnnotationReviewControlExpected(key: 'eru', label: 'Eru'),
    );
    await pumpScreen(tester);
    await tapText(tester, "Oui, c'est bien ça");
    await tapText(tester, 'Valider et suivante');
    await tester.pump(undoWindow);
    await tester.pump();
    expect(find.text("Pas tout à fait : c'était Eru"), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text("Pas tout à fait : c'était Eru"), findsNothing);
  });

  testWidgets("ingrédients et portion partent avec l'avis", (tester) async {
    await pumpScreen(tester);
    await tapText(tester, "Oui, c'est bien ça");
    await tapText(tester, 'Ingrédients et portion (facultatif)');
    expect(find.text('Feuilles'), findsOneWidget); // détecté par le scan
    await tapText(tester, 'Arachide'); // ajouté depuis la grille
    await tapText(tester, 'Grande');
    await tapText(tester, 'Valider');
    expect(find.text('2 ingrédients · Grande'), findsOneWidget);

    await tapText(tester, 'Valider et suivante');
    await tester.pump(undoWindow);
    await tester.pump();
    final input = repo.reviews.single.$2;
    expect(input.items?.map((i) => (i.foodId, i.grams)), [
      ('f-leaves', 180),
      ('f-peanut', 40),
    ]);
    expect(input.portion, AnnotationPortion.large);
  });

  testWidgets('remise à niveau : bandeau des cartes guidées', (tester) async {
    repo.profile = annotatorProfile(
      tier: AnnotatorTier.retrain,
      score: 64,
      retrain: AnnotatorReliabilityRetrain(passed: 5, required_: 20),
    );
    await pumpScreen(tester);
    expect(
      find.text("Tes avis ne comptent plus pour l'instant"),
      findsOneWidget,
    );
    expect(find.text('5 sur 20 réussies'), findsOneWidget);
  });

  testWidgets('Valider reste désactivé sans réponse', (tester) async {
    await pumpScreen(tester);
    await tapText(tester, 'Valider et suivante');
    expect(find.text('Carte 1 sur 3'), findsOneWidget);
  });

  testWidgets('Oui puis Valider : carte suivante et avis confirmé', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tapText(tester, "Oui, c'est bien ça");
    await tapText(tester, 'Valider et suivante');
    expect(find.text('Carte 2 sur 3'), findsOneWidget);
    expect(find.text('Avis envoyé'), findsOneWidget);

    await tester.pump(undoWindow);
    await tester.pumpAndSettle();
    expect(repo.reviews.single.$2.verdict, AnnotationVerdict.confirm);
  });

  testWidgets('Non ouvre la grille ; le plat choisi part en correction', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tapText(tester, "Non, c'est un autre plat");
    expect(find.text("C'est plutôt…"), findsOneWidget);

    await tapText(tester, 'Okok');
    await tapText(tester, 'Valider : Okok');
    expect(find.text("Non, c'est un autre plat · Okok"), findsOneWidget);

    await tapText(tester, 'Valider et suivante');
    await tester.pump(undoWindow);
    await tester.pumpAndSettle();
    final input = repo.reviews.single.$2;
    expect(input.verdict, AnnotationVerdict.wrongDish);
    expect(input.correctedDishKey, 'okok');
  });

  testWidgets('Inexploitable demande la raison', (tester) async {
    await pumpScreen(tester);
    await tapText(tester, 'Photo inexploitable');
    await tapText(tester, 'Floue');
    await tester.pump(undoWindow);
    await tester.pumpAndSettle();
    final input = repo.reviews.single.$2;
    expect(input.verdict, AnnotationVerdict.unusable);
    expect(
      input.unusableReason,
      AnnotationReviewInputUnusableReasonEnum.blurry,
    );
  });

  testWidgets('Annuler ramène la carte', (tester) async {
    await pumpScreen(tester);
    await tapText(tester, 'Je ne sais pas');
    expect(find.text('Carte 2 sur 3'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Carte 1 sur 3'), findsOneWidget);
    await tester.pump(undoWindow);
    expect(repo.reviews, isEmpty);
  });

  testWidgets('fin de série', (tester) async {
    repo.cards = [card('a1')];
    await pumpScreen(tester);
    await tapText(tester, 'Je ne sais pas');
    expect(find.text('Série terminée'), findsOneWidget);
    expect(find.text('1 avis envoyé. Merci !'), findsOneWidget);
    await tester.pump(undoWindow);
    await tester.pumpAndSettle();
  });

  testWidgets('file vide', (tester) async {
    repo.cards = [];
    await pumpScreen(tester);
    expect(
      find.text("Aucune carte pour l'instant. Reviens un peu plus tard."),
      findsOneWidget,
    );
  });
}

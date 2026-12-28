import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo_annot/features/review/offline_store.dart';
import 'package:omeo_annot/features/review/review_controller.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';

import 'helpers/fakes.dart';

final _confirm = AnnotationReviewInput(verdict: AnnotationVerdict.confirm);

void main() {
  late FakeAnnotRepository repo;
  late ProviderContainer container;
  late MemoryOfflineStore store;

  // testWidgets : le minuteur d'annulation avance avec tester.pump.
  Future<ReviewController> start(WidgetTester tester) async {
    container = ProviderContainer(
      overrides: [
        annotRepositoryProvider.overrideWithValue(repo),
        offlineReviewStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
    container.listen(reviewProvider(null), (_, _) {});
    await tester.pump();
    return container.read(reviewProvider(null).notifier);
  }

  ReviewState state() => container.read(reviewProvider(null));

  setUp(() {
    repo = FakeAnnotRepository();
    store = MemoryOfflineStore();
  });

  testWidgets('renvoie les avis restés sur le téléphone', (tester) async {
    store.saved = [(analysisId: 'old', input: _confirm)];
    await start(tester);
    await tester.pump();
    expect(repo.reviews.map((r) => r.$1), ['old']);
    expect(store.saved, isEmpty);
  });

  testWidgets('garde sur le téléphone ce qui ne part pas', (tester) async {
    final controller = await start(tester);
    await controller.submit(_confirm);
    expect(store.saved.map((r) => r.analysisId), ['a1']); // en attente
    repo.reviewFailures.add(const NetworkFailure());
    await tester.pump(undoWindow);
    await tester.pump();
    expect(store.saved.map((r) => r.analysisId), ['a1']);
    expect(state().unsent, 1);
  });

  testWidgets('expose le retour sur une photo de contrôle', (tester) async {
    repo.controls['a1'] = AnnotationReviewControl(
      correct: true,
      expected: null,
    );
    final controller = await start(tester);
    await controller.submit(_confirm);
    expect(state().feedbackSeq, 0); // pas encore envoyé
    await tester.pump(undoWindow);
    expect(state().feedbackSeq, 1);
    expect(state().feedback?.correct, isTrue);

    await controller.submit(_confirm); // a2 : carte ordinaire
    await tester.pump(undoWindow);
    expect(state().feedbackSeq, 1);
  });

  testWidgets('charge la file', (tester) async {
    await start(tester);
    expect(state().loading, isFalse);
    expect(state().current?.analysisId, 'a1');
    expect(state().next?.analysisId, 'a2');
  });

  testWidgets("l'avis part après la fenêtre d'annulation", (tester) async {
    final controller = await start(tester);
    await controller.submit(_confirm);
    expect(state().current?.analysisId, 'a2');
    expect(state().undoable, isTrue);
    expect(repo.reviews, isEmpty);

    await tester.pump(undoWindow);
    expect(repo.reviews.single.$1, 'a1');
    expect(state().undoable, isFalse);
  });

  testWidgets('annuler revient sur la carte sans rien envoyer', (tester) async {
    final controller = await start(tester);
    await controller.submit(_confirm);
    controller.undo();
    expect(state().current?.analysisId, 'a1');
    expect(state().sent, 0);

    await tester.pump(undoWindow * 2);
    expect(repo.reviews, isEmpty);
  });

  testWidgets("l'avis suivant envoie tout de suite le précédent", (
    tester,
  ) async {
    final controller = await start(tester);
    await controller.submit(_confirm);
    await controller.submit(_confirm);
    expect(repo.reviews.map((r) => r.$1), ['a1']);
    await tester.pump(undoWindow);
    expect(repo.reviews.map((r) => r.$1), ['a1', 'a2']);
  });

  testWidgets('coupure réseau : renvoyé à la série suivante', (tester) async {
    repo.reviewFailures.add(const NetworkFailure());
    final controller = await start(tester);
    await controller.submit(_confirm);
    await tester.pump(undoWindow);
    expect(state().unsent, 1);
    expect(repo.reviews, isEmpty);

    await controller.load();
    expect(repo.reviews.single.$1, 'a1');
    expect(state().unsent, 0);
  });

  testWidgets('carte déjà tranchée (404) : avis abandonné', (tester) async {
    repo.reviewFailures.add(const ProblemFailure(status: 404, code: 'x'));
    final controller = await start(tester);
    await controller.submit(_confirm);
    await tester.pump(undoWindow);
    expect(state().unsent, 0);

    await controller.flush();
    expect(repo.reviews, isEmpty);
  });

  testWidgets('série finie une fois les cartes épuisées', (tester) async {
    repo.cards = [card('a1')];
    final controller = await start(tester);
    await controller.submit(_confirm);
    expect(state().finished, isTrue);
    expect(state().sent, 1);
    await tester.pump(undoWindow);
  });

  testWidgets('échec de chargement exposé', (tester) async {
    repo.queueFailure = const NetworkFailure();
    await start(tester);
    expect(state().failure, isA<NetworkFailure>());
    expect(state().finished, isFalse);
  });
}

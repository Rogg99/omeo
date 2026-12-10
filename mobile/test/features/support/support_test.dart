import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/features/profile/data/photo_picker.dart';
import 'package:omeo/features/support/application/support_controllers.dart';
import 'package:omeo/features/support/data/device_details.dart';
import 'package:omeo/features/support/presentation/help_screens.dart';
import 'package:omeo/mock/fixtures/support_fixtures.dart';
import 'package:omeo/mock/mock_backend_provider.dart';
import 'package:omeo/mock/support_mock.dart';
import 'package:omeo_api/omeo_api.dart';

import '../auth/auth_test_app.dart';

/// Capture d'écran factice : jamais la vraie galerie dans les tests.
final class _FakePicker implements PhotoPicker {
  @override
  Future<Uint8List?> pick(PhotoOrigin origin) async =>
      Uint8List.fromList([0xff, 0xd8, 0xff]);
}

final List<Override> _overrides = [
  ...supportMockOverrides(),
  photoPickerProvider.overrideWithValue(_FakePicker()),
  deviceDetailsProvider.overrideWith(
    (ref) async => (
      appVersion: '1.0.0',
      build: '124',
      os: 'Android 15',
      device: 'Pixel 8',
    ),
  ),
];

void main() {
  group('FAQ (SUP-01)', () {
    test('filtre par rubrique puis par texte, sans casse', () {
      final faq = faqFixture();
      expect(filterFaq(faq, (query: '', category: null)), hasLength(4));
      expect(
        filterFaq(faq, (query: '', category: 'Abonnement')).single.question,
        'Comment résilier mon abonnement ?',
      );
      expect(
        filterFaq(faq, (query: 'HEALTH', category: null)).single.question,
        'Mes pas ne se synchronisent pas',
      );
      expect(filterFaq(faq, (query: 'zzz', category: null)), isEmpty);
    });

    testWidgets('recherche, réponse dépliée et demandes en cours', (
      tester,
    ) async {
      final opened = <String>[];
      await pumpWithMocks(
        tester,
        HelpScreen(onWrite: () {}, onOpenTicket: opened.add),
        overrides: _overrides,
      );
      expect(find.text('Questions fréquentes'.toUpperCase()), findsOne);
      await tester.tap(find.text('Mes pas ne se synchronisent pas'));
      await tester.pumpAndSettle();
      expect(find.textContaining('vérifie que « Pas »'), findsOne);
      await tester.tap(find.text('Erreur de synchronisation'));
      expect(opened, [syncTicketId]);
      await tester.enterText(find.byType(TextField).first, 'introuvable');
      await tester.pumpAndSettle();
      expect(
        find.text('Aucune réponse ne correspond. Écris-nous !'),
        findsOne,
      );
    });
  });

  group('contact (SUP-02, SUP-03)', () {
    testWidgets('valide, joint la capture et renvoie le numéro', (
      tester,
    ) async {
      final sent = <String>[];
      await pumpWithMocks(
        tester,
        ContactScreen(onSent: sent.add),
        overrides: _overrides,
      );
      expect(find.textContaining('Pixel 8, Android 15'), findsOne);
      await tester.tap(find.text('Envoyer'));
      await tester.pumpAndSettle();
      expect(find.text('Écris au moins 3 caractères.'), findsOne);
      expect(find.text('Écris au moins 10 caractères.'), findsOne);

      await tester.tap(find.text('Problème technique'));
      await tester.enterText(
        find.byType(TextField).at(0),
        'Mes pas ne remontent plus',
      );
      await tester.enterText(
        find.byType(TextField).at(1),
        'Depuis hier, la jauge reste bloquée à 0.',
      );
      await tester.tap(find.text("Ajouter une capture d'écran (facultatif)"));
      await tester.pumpAndSettle();
      expect(find.text("Capture d'écran ajoutée"), findsOne);
      await tester.tap(find.text('Envoyer'));
      await tester.pumpAndSettle();
      expect(sent, ['NY-10235']);
    });

    test('même clé après un échec : aucun doublon', () async {
      final backend = instantBackend();
      final container = ProviderContainer(
        overrides: [
          mockBackendProvider.overrideWithValue(backend),
          ..._overrides,
        ],
      );
      addTearDown(container.dispose);
      const draft = (
        category: TicketCategory.question,
        subject: 'Question',
        message: 'Une question sur mon objectif.',
        screenshot: null,
      );
      backend.setNetworkDown(down: true);
      expect(
        await container.read(ticketSenderProvider.notifier).send(draft),
        isNull,
      );
      backend.setNetworkDown(down: false);
      final number = await container
          .read(ticketSenderProvider.notifier)
          .send(draft);
      expect(number, 'NY-10235');
      expect(await container.read(ticketsProvider.future), hasLength(2));
    });

    testWidgets('message envoyé : délai et email', (tester) async {
      await pumpWithMocks(
        tester,
        TicketSentScreen(number: 'NY-10235', onDone: () {}),
        overrides: _overrides,
      );
      expect(find.text('Message envoyé'), findsOne);
      expect(find.text('Demande NY-10235'), findsOne);
    });
  });

  testWidgets('fil de la demande (SUP-04) sans note interne', (tester) async {
    await pumpWithMocks(
      tester,
      const TicketScreen(id: syncTicketId),
      overrides: _overrides,
    );
    expect(find.text('Erreur de synchronisation'), findsOne);
    expect(find.text('Répondu'), findsOne);
    expect(find.textContaining('Bonjour Awa'), findsOne);
    expect(find.textContaining('Autorisation « Pas » retirée'), findsNothing);

    await tester.enterText(
      find.byType(TextField),
      'Toujours le même souci après la mise à jour.',
    );
    await tester.pump();
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle();
    expect(find.text('Réponse envoyée'), findsOne);
    expect(
      find.textContaining('Toujours le même souci après la mise à jour.'),
      findsOne,
    );
    expect(find.text('En cours'), findsOne);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/notifications/application/notifications_controllers.dart';
import 'package:omeo/features/notifications/notifications_routes.dart';
import 'package:omeo/features/notifications/presentation/notification_settings_screen.dart';
import 'package:omeo/features/notifications/presentation/notifications_screen.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo/mock/mock_backend_provider.dart';
import 'package:omeo/mock/notifications_mock.dart';
import 'package:omeo/mock/profile_mock.dart';

import '../auth/auth_test_app.dart';

final List<Override> _overrides = [
  ...notificationsMockOverrides(),
  ...profileMockOverrides(),
];

void main() {
  group('liens profonds', () {
    test('seuls les liens internes sont suivis', () {
      expect(notificationPath('omeo://journal'), '/journal');
      expect(
        notificationPath('omeo://help/tickets/42?from=push'),
        '/help/tickets/42?from=push',
      );
      expect(notificationPath('/progress'), '/progress');
      expect(notificationPath('https://exemple.com/piege'), isNull);
      expect(notificationPath('//exemple.com'), isNull);
      expect(notificationPath('javascript:alert(1)'), isNull);
    });
  });

  group('centre de notifications (NOT-01, NOT-02)', () {
    testWidgets('groupées par jour, ouverture et lecture', (tester) async {
      final opened = <String>[];
      final container = await pumpWithMocks(
        tester,
        NotificationsScreen(onOpenSettings: () {}, onOpen: opened.add),
        overrides: _overrides,
      );
      expect(find.text("AUJOURD'HUI"), findsOne);
      expect(find.text('HIER'), findsOne);
      expect(find.text('Non lues · 3'), findsOne);
      await tester.tap(find.textContaining('Et ce déjeuner ?').first);
      await tester.pumpAndSettle();
      expect(opened, ['omeo://journal']);
      expect(container.read(notificationsProvider).value?.unreadCount, 2);
    });

    testWidgets('tout marquer lu vide le filtre « non lues »', (tester) async {
      final container = await pumpWithMocks(
        tester,
        NotificationsScreen(onOpenSettings: () {}, onOpen: (_) {}),
        overrides: _overrides,
      );
      await tester.tap(find.text('Tout marquer lu'));
      await tester.pumpAndSettle();
      container.read(notificationFilterProvider.notifier).filter =
          NotificationFilter.unread;
      await tester.pumpAndSettle();
      expect(find.text('Tu as tout lu.'), findsOne);
      expect(await container.read(unreadNotificationsProvider.future), 0);
    });

    testWidgets('premier lancement : état vide calme', (tester) async {
      var settings = 0;
      await pumpWithMocks(
        tester,
        NotificationsScreen(onOpenSettings: () => settings++, onOpen: (_) {}),
        backend: instantBackend(scenario: MockScenario.firstLaunch),
        overrides: _overrides,
      );
      expect(find.text('Tout est calme'), findsOne);
      await tester.tap(find.text('Choisir ce que je reçois'));
      expect(settings, 1);
    });
  });

  group('réglages (NOT-03)', () {
    testWidgets('catégories, abonnement verrouillé, heures calmes', (
      tester,
    ) async {
      final container = await pumpWithMocks(
        tester,
        const NotificationSettingsScreen(),
        overrides: _overrides,
      );
      expect(find.text('08:00 · 12:30 · 19:30'), findsOne);
      expect(find.text('Chaque lundi'), findsOne);
      expect(find.text('22:00 – 07:00'), findsOne);
      // La ligne est lue d'un bloc : titre, détail, puis l'état verrouillé.
      expect(
        find.bySemanticsLabel(RegExp(r'^Abonnement\n.*\nToujours actif\n')),
        findsOne,
      );
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(OmeoListTile, 'Prévention'),
          matching: find.byType(OmeoSwitch),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        container
            .read(notificationPreferencesProvider)
            .value
            ?.categories
            .isOn(NotificationCategory.prevention),
        isTrue,
      );
    });

    test('nouveautés et offres : l’accord marketing est donné aussi', () async {
      final backend = instantBackend();
      final container = ProviderContainer(
        overrides: [
          mockBackendProvider.overrideWithValue(backend),
          ..._overrides,
        ],
      );
      addTearDown(container.dispose);
      await container.read(notificationPreferencesProvider.future);
      final ok = await container
          .read(notificationPreferencesProvider.notifier)
          .toggle(NotificationCategory.campaigns, on: true);
      expect(ok, isTrue);
      expect(backend.state['profile.marketing'], isTrue);
    });

    test('échec : la valeur précédente revient', () async {
      final backend = instantBackend();
      final container = ProviderContainer(
        overrides: [
          mockBackendProvider.overrideWithValue(backend),
          ..._overrides,
        ],
      );
      addTearDown(container.dispose);
      await container.read(notificationPreferencesProvider.future);
      backend.setNetworkDown(down: true);
      final ok = await container
          .read(notificationPreferencesProvider.notifier)
          .toggle(NotificationCategory.hydration, on: false);
      expect(ok, isFalse);
      expect(
        container
            .read(notificationPreferencesProvider)
            .value
            ?.categories
            .isOn(NotificationCategory.hydration),
        isTrue,
      );
    });
  });
}

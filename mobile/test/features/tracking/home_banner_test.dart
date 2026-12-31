import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/features/tracking/presentation/home_screen.dart';
import 'package:omeo/mock/auth_mock.dart';
import 'package:omeo/mock/fixtures/auth_fixtures.dart';
import 'package:omeo/mock/tracking_mock.dart';

import '../auth/auth_test_app.dart';

const HomeNavigation _navigation = (
  openHelp: null,
  openNotifications: null,
  quickAction: null,
  openJournal: null,
  openShortcut: null,
  openProgram: null,
  openChallenge: null,
  openRewards: null,
  openArticle: null,
  openBlog: null,
);

const _body =
    'Confirme ton email pour sécuriser ton compte et valider ton parrainage.';

void main() {
  testWidgets('email à confirmer : bannière fermable (ACC-06)', (tester) async {
    final backend = instantBackend();
    backend.state[meStateKey] = meFixture(emailVerified: false);
    await pumpWithMocks(
      tester,
      const Scaffold(
        body: HomeScreen(navigation: _navigation, unreadNotifications: 2),
      ),
      backend: backend,
      overrides: trackingMockOverrides(),
    );
    expect(find.text(_body), findsOne);
    expect(find.text("Renvoyer l'email"), findsOne);
    expect(find.bySemanticsLabel('Notifications, 2 non lues'), findsOne);
    await tester.tap(find.bySemanticsLabel('Fermer'));
    await tester.pumpAndSettle();
    expect(find.text(_body), findsNothing);
  });

  testWidgets("renvoyer l'email : toast de confirmation (ACC-06)", (
    tester,
  ) async {
    final backend = instantBackend();
    backend.state[meStateKey] = meFixture(emailVerified: false);
    await pumpWithMocks(
      tester,
      const Scaffold(
        body: HomeScreen(navigation: _navigation, unreadNotifications: 0),
      ),
      backend: backend,
      overrides: trackingMockOverrides(),
    );
    await tester.tap(find.text("Renvoyer l'email"));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOne);
  });

  testWidgets('email confirmé : pas de bannière', (tester) async {
    await pumpWithMocks(
      tester,
      const Scaffold(
        body: HomeScreen(navigation: _navigation, unreadNotifications: 0),
      ),
      overrides: trackingMockOverrides(),
    );
    expect(find.text(_body), findsNothing);
  });
}

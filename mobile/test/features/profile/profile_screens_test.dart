import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/core/offline/offline_queue.dart';
import 'package:omeo/core/offline/offline_store.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/auth/application/session.dart';
import 'package:omeo/features/profile/application/app_settings.dart';
import 'package:omeo/features/profile/application/profile_controllers.dart';
import 'package:omeo/features/profile/presentation/account_screen.dart';
import 'package:omeo/features/profile/presentation/body_goal_screen.dart';
import 'package:omeo/features/profile/presentation/delete_account_screen.dart';
import 'package:omeo/features/profile/presentation/privacy_screen.dart';
import 'package:omeo/features/profile/presentation/profile_screen.dart';
import 'package:omeo/features/profile/presentation/settings_screens.dart';
import 'package:omeo/features/support/data/device_details.dart';
import 'package:omeo/mock/fixtures/auth_fixtures.dart';
import 'package:omeo/mock/meals_mock.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo/mock/profile_mock.dart';
import 'package:omeo/mock/tracking_mock.dart';
import 'package:omeo_api/omeo_api.dart';

import '../auth/auth_test_app.dart';

List<Override> _overrides({WidgetBuilder? devPanel}) => [
  ...profileMockOverrides(devPanel: false),
  ...mealsMockOverrides(),
  ...trackingMockOverrides(),
  offlineStoreProvider.overrideWithValue(MemoryOfflineStore()),
  connectivityProvider.overrideWith((ref) => Stream.value(true)),
  deviceDetailsProvider.overrideWith(
    (ref) async => (
      appVersion: '1.0.0',
      build: '124',
      os: 'Android 15',
      device: 'Pixel 8',
    ),
  ),
  devPanelProvider.overrideWithValue(devPanel),
];

ProfileNavigation _navigation({VoidCallback? openSettings}) => (
  openSettings: openSettings ?? () {},
  editBody: () {},
  openAccount: () {},
  openHealth: () {},
  openHelp: () {},
  openSubscription: null,
  discoverPlus: () {},
  openReferral: () {},
  openRewards: null,
);

SettingsNavigation _settingsNavigation({
  VoidCallback? rateInStore,
  VoidCallback? contactSupport,
}) => (
  openLanguage: () {},
  openUnits: () {},
  openNotifications: () {},
  openPrivacy: () {},
  openHelp: () {},
  openDeleteAccount: () {},
  rateInStore: rateInStore ?? () {},
  contactSupport: contactSupport ?? () {},
);

void main() {
  group('profil (PRF-01)', () {
    testWidgets('identité, offre, corps et raccourcis', (tester) async {
      var settings = 0;
      await pumpWithMocks(
        tester,
        ProfileScreen(navigation: _navigation(openSettings: () => settings++)),
        overrides: _overrides(),
      );
      expect(find.text('Awa Diallo'), findsOne);
      expect(find.text(demoEmail), findsOne);
      expect(find.text('Offre Free'), findsOne);
      expect(find.text('Mon corps et mon objectif'), findsOne);
      expect(find.text('Yaoundé'), findsOne);
      expect(find.text('Perdre du poids +2'), findsOne);
      expect(find.text('Mon compte'), findsOne);
      await tester.tap(find.bySemanticsLabel('Paramètres'));
      expect(settings, 1);
    });

    testWidgets('essai : date de fin et quotas renvoyés par l’API', (
      tester,
    ) async {
      await pumpWithMocks(
        tester,
        ProfileScreen(navigation: _navigation()),
        backend: instantBackend(scenario: MockScenario.trial),
        overrides: _overrides(),
      );
      expect(find.text('Essai Plus'), findsOne);
      expect(find.textContaining('Jusqu'), findsOne);
      expect(find.text('Analyses photo'), findsOne);
    });
  });

  group('corps et objectif (PRF-02)', () {
    testWidgets('enregistre et annonce le nouvel objectif', (tester) async {
      final container = await pumpWithMocks(
        tester,
        const BodyGoalScreen(),
        overrides: _overrides(),
      );
      expect(
        find.text(
          'Ton objectif calorique sera recalculé par Omeo après '
          "l'enregistrement.",
        ),
        findsOne,
      );
      final target = find.widgetWithText(TextField, '74');
      await tester.enterText(target, '72');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(container.read(meProvider).value?.targets.kcal, 2290);
      expect(container.read(meProvider).value?.profile.targetWeightKg, 72);
    });

    testWidgets('refuse une cible hors bornes et sans objectif', (
      tester,
    ) async {
      final container = await pumpWithMocks(
        tester,
        const BodyGoalScreen(),
        overrides: _overrides(),
      );
      await tester.enterText(find.widgetWithText(TextField, '74'), '12');
      for (final goal in ['Perdre du poids', 'Manger équilibré']) {
        await tester.tap(find.text(goal));
      }
      await tester.tap(find.text('Prévenir le diabète'));
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Indique une valeur entre'), findsOne);
      expect(find.text('Choisis au moins un objectif.'), findsOne);
      expect(container.read(meProvider).value?.targets.kcal, 2340);
    });
  });

  group('compte (PRF-03, PRF-04)', () {
    testWidgets('modes de connexion et appareils, déconnexion d’un appareil', (
      tester,
    ) async {
      await pumpWithMocks(
        tester,
        const AccountScreen(),
        overrides: _overrides(),
      );
      expect(find.text('Lié · awa.diallo@gmail.com'), findsOne);
      expect(find.text('Non lié'), findsOne);
      expect(find.text('Pixel 8 · cet appareil'), findsOne);
      expect(find.text('Galaxy A54'), findsOne);
      await tester.tap(find.bySemanticsLabel('Déconnecter Galaxy A54'));
      await tester.pumpAndSettle();
      expect(find.text('Galaxy A54'), findsNothing);
      expect(find.text('Appareil déconnecté'), findsOne);
    });

    testWidgets('lier Apple puis délier Google après confirmation', (
      tester,
    ) async {
      await pumpWithMocks(
        tester,
        const AccountScreen(),
        overrides: _overrides(),
      );
      await tester.tap(find.bySemanticsLabel('Lier Apple'));
      await tester.pumpAndSettle();
      expect(find.text('Apple est lié à ton compte'), findsOne);
      expect(find.text('Non lié'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Délier Google'));
      await tester.pumpAndSettle();
      expect(find.text('Délier Google ?'), findsOne);
      await tester.tap(find.widgetWithText(OmeoButton, 'Délier'));
      await tester.pumpAndSettle();
      expect(find.text("Google n'est plus lié"), findsOne);
      expect(find.text('Lié · awa.diallo@gmail.com'), findsNothing);
    });

    testWidgets('mot de passe : règles en direct, erreur de l’API', (
      tester,
    ) async {
      await pumpWithMocks(
        tester,
        const Scaffold(body: PasswordForm(hasPassword: true)),
        overrides: _overrides(),
      );
      final submit = find.widgetWithText(OmeoButton, 'Mettre à jour');
      expect(tester.widget<OmeoButton>(submit).onPressed, isNull);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'mauvais');
      await tester.enterText(fields.at(1), 'Nouveau2026!');
      await tester.enterText(fields.at(2), 'Nouveau2026!');
      await tester.pump();
      expect(tester.widget<OmeoButton>(submit).onPressed, isNotNull);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Le mot de passe actuel est incorrect.'), findsOne);
    });
  });

  group('paramètres (PRF-06 à PRF-08, PRF-10, PRF-13)', () {
    testWidgets('apparence enregistrée, version et panneau de dev', (
      tester,
    ) async {
      final container = await pumpWithMocks(
        tester,
        SettingsScreen(navigation: _settingsNavigation()),
        overrides: _overrides(devPanel: (_) => const Text('Panneau dev')),
      );
      await tester.tap(find.text('Sombre'));
      await tester.pumpAndSettle();
      expect(container.read(appSettingsProvider).themeMode, ThemeMode.dark);
      expect(
        container.read(meProvider).value?.preferences.theme,
        MePreferencesThemeEnum.dark,
      );
      final version = find.text('Omeo 1.0.0 (124) · Android 15');
      await tester.scrollUntilVisible(version, 200);
      for (var i = 0; i < 5; i++) {
        await tester.tap(version);
      }
      await tester.pumpAndSettle();
      expect(find.text('Panneau dev'), findsOne);
    });

    testWidgets('unités : la livre devient l’unité de poids', (tester) async {
      final container = await pumpWithMocks(
        tester,
        const UnitsScreen(),
        overrides: _overrides(),
      );
      await tester.tap(find.text('lb'));
      await tester.pumpAndSettle();
      expect(
        container.read(meProvider).value?.preferences.unitWeight,
        MePreferencesUnitWeightEnum.lb,
      );
    });

    testWidgets('déconnexion de cet appareil', (tester) async {
      final container = await pumpWithMocks(
        tester,
        const Scaffold(body: SignOutSheet()),
        overrides: _overrides(),
      );
      await container
          .read(sessionProvider.notifier)
          .signIn(
            authResult(meFixture(tier: 'free')),
          );
      await tester.tap(find.text('De cet appareil'));
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider), SessionStatus.signedOut);
    });

    testWidgets('note basse : le support plutôt que le store', (tester) async {
      var store = 0;
      var contact = 0;
      await pumpWithMocks(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showRatingSheet(
                context,
                onRateInStore: () => store++,
                onContact: () => contact++,
              ),
              child: const Text('noter'),
            ),
          ),
        ),
        overrides: _overrides(),
      );
      await tester.tap(find.text('noter'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('2 étoiles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Écrire au support'));
      await tester.pumpAndSettle();
      expect((store, contact), (0, 1));
    });
  });

  group('confidentialité (PRF-09)', () {
    testWidgets('documents acceptés et consentement marketing', (
      tester,
    ) async {
      await pumpWithMocks(
        tester,
        PrivacyScreen(openDocument: (_) {}),
        overrides: _overrides(),
      );
      expect(find.text("Conditions d'utilisation"), findsOne);
      expect(find.text('Requis'), findsOne);
      await tester.tap(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) =>
                w is Semantics && w.properties.label == 'Nouveautés et offres',
          ),
          matching: find.byType(Switch),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Préférence enregistrée'), findsOne);
      await tester.tap(find.text("Demander l'export"));
      await tester.pumpAndSettle();
      expect(find.textContaining('en préparation'), findsOne);
    });
  });

  group('suppression (PRF-11, PRF-12)', () {
    testWidgets('mot de passe faux puis suppression programmée', (
      tester,
    ) async {
      final container = await pumpWithMocks(
        tester,
        DeleteAccountScreen(onManageStoreSubscription: () {}),
        overrides: _overrides(),
      );
      await container
          .read(sessionProvider.notifier)
          .signIn(
            authResult(meFixture(tier: 'free')),
          );
      await tester.pumpAndSettle();
      expect(find.text('On est tristes de te voir partir'), findsOne);
      await tester.tap(find.text('Trop cher'));
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'faux');
      await tester.pump();
      await tester.tap(find.text('Supprimer définitivement'));
      await tester.pumpAndSettle();
      expect(find.text('Mot de passe incorrect.'), findsOne);
      await tester.enterText(find.byType(TextField), demoPassword);
      await tester.pump();
      await tester.tap(find.text('Supprimer définitivement'));
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider), SessionStatus.signedOut);
    });
  });
}

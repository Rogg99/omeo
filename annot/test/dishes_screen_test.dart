import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/app/providers.dart';
import 'package:omeo_annot/app/router.dart';
import 'package:omeo_annot/features/dishes/dish_screen.dart';
import 'package:omeo_annot/features/dishes/dishes_providers.dart';
import 'package:omeo_annot/features/dishes/dishes_screen.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';

import 'helpers/fakes.dart';

void main() {
  late FakeAnnotRepository repo;

  setUp(() => repo = FakeAnnotRepository());

  /// Mini-routeur : onglets, détail d'un plat et série (écran vide ici).
  Future<void> pump(WidgetTester tester, String location) async {
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: Paths.today,
          builder: (_, _) =>
              const Scaffold(body: DishesScreen(period: DishPeriod.day)),
        ),
        GoRoute(
          path: Paths.week,
          builder: (_, _) =>
              const Scaffold(body: DishesScreen(period: DishPeriod.week)),
        ),
        GoRoute(
          path: '/dishes/:key',
          builder: (_, state) => DishScreen(
            dishKey: state.pathParameters['key']!,
            period: DishPeriod.parse(state.uri.queryParameters['period']),
          ),
        ),
        GoRoute(
          path: Paths.review,
          builder: (_, state) =>
              Text('série ${state.uri.queryParameters['dish']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          annotRepositoryProvider.overrideWithValue(repo),
          deviceTimezoneProvider.overrideWithValue('Africa/Douala'),
        ],
        child: MaterialApp.router(
          locale: const Locale('fr'),
          theme: OmeoTheme.light(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("plats du jour : fuseau du téléphone, cartes, pas d'extras", (
    tester,
  ) async {
    await pump(tester, Paths.today);
    expect(repo.dishRequests.single, ('*', 'day', 'Africa/Douala'));
    expect(find.text('Plats du jour'), findsOneWidget);
    expect(find.text('Ndolé'), findsOneWidget);
    expect(find.text('Soya'), findsOneWidget);
    expect(find.text('Nouveau'), findsOneWidget);
    expect(find.text('Confusions fréquentes'), findsNothing);
  });

  testWidgets("filtre « Peu d'avis »", (tester) async {
    await pump(tester, Paths.today);
    await tester.tap(find.text("Peu d'avis"));
    await tester.pumpAndSettle();
    expect(find.text('Ndolé'), findsNothing);
    expect(find.text('Soya'), findsOneWidget);
  });

  testWidgets('filtre « À trancher »', (tester) async {
    await pump(tester, Paths.today);
    await tester.tap(find.widgetWithText(FilterChip, 'À trancher'));
    await tester.pumpAndSettle();
    expect(find.text('Ndolé'), findsOneWidget);
    expect(find.text('Soya'), findsNothing);
  });

  testWidgets("semaine : taux de l'IA, tendance et confusions", (
    tester,
  ) async {
    await pump(tester, Paths.week);
    expect(find.text("L'IA a vu juste 62 % du temps"), findsOneWidget);
    expect(find.text('-8 pts vs semaine précédente'), findsOneWidget);
    expect(find.text('Confusions fréquentes'), findsOneWidget);
    expect(find.text('×12'), findsOneWidget);
  });

  testWidgets('une carte ouvre le détail, qui lance la série du plat', (
    tester,
  ) async {
    await pump(tester, Paths.week);
    await tester.tap(find.text('Ndolé'));
    await tester.pumpAndSettle();
    expect(repo.dishRequests.last, ('ndole', 'week', 'Africa/Douala'));
    expect(find.text('Corrigé en Eru'), findsOneWidget);
    expect(
      find.text("Corrigé en Eru · 4 personnes, 80 % d'accord"),
      findsOneWidget,
    );

    await tester.tap(find.text('Annoter ce plat'));
    await tester.pumpAndSettle();
    expect(find.text('série ndole'), findsOneWidget);
  });
}

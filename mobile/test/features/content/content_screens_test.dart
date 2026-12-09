import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/features/content/presentation/plant_screen.dart';
import 'package:omeo/features/content/presentation/plants_screen.dart';
import 'package:omeo/features/content/presentation/prevention_screen.dart';
import 'package:omeo/features/content/presentation/recipe_screen.dart';
import 'package:omeo/features/content/presentation/recipes_screen.dart';
import 'package:omeo/mock/content_mock.dart';
import 'package:omeo/mock/fixtures/content_fixtures.dart';
import 'package:omeo/mock/meals_mock.dart';
import 'package:omeo/mock/mock_backend.dart';

import '../auth/auth_test_app.dart';

final _taps = <String>[];

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  MockScenario scenario = MockScenario.free,
}) async {
  await pumpWithMocks(
    tester,
    child,
    backend: instantBackend(scenario: scenario),
    overrides: [...contentMockOverrides(), ...mealsMockOverrides()],
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(_taps.clear);

  testWidgets('REC-01 : recettes, ouverture d’une fiche', (tester) async {
    await _pump(
      tester,
      RecipesScreen(onBack: () {}, onRecipe: (r) => _taps.add(r.id)),
    );
    expect(find.text('Recettes'), findsWidgets);
    await tester.tap(find.text('Ndolé allégé aux crevettes'));
    expect(_taps, [ndoleRecipeId]);
  });

  testWidgets('REC-02 : apports par portion, ingrédients et étapes', (
    tester,
  ) async {
    await _pump(
      tester,
      RecipeScreen(
        recipeId: ndoleRecipeId,
        navigation: (
          onBack: () {},
          onPlus: () => _taps.add('plus'),
          onSaved: (_) => _taps.add('saved'),
          onQueued: () => _taps.add('queued'),
          onPlant: _taps.add,
        ),
      ),
    );
    expect(find.text('Ndolé allégé aux crevettes'), findsOne);
    expect(find.text('PAR PORTION'), findsOne);
    expect(find.text('Ingrédients'), findsOne);
    expect(find.text('Ajouter à mon repas'), findsOne);
  });

  testWidgets('PLT-01 : plantes, avertissement, ouverture d’une fiche', (
    tester,
  ) async {
    await _pump(
      tester,
      PlantsScreen(
        navigation: (
          onBack: () {},
          onPlant: (p) => _taps.add(p.id),
          onPrevention: () => _taps.add('prevention'),
        ),
      ),
    );
    expect(
      find.text('Contenus informatifs. Ils ne remplacent pas un avis médical.'),
      findsWidgets,
    );
    await tester.tap(find.text('Baobab'));
    expect(_taps, [baobabId]);
  });

  testWidgets('PLT-02 : fiche plante', (tester) async {
    await _pump(
      tester,
      PlantScreen(plantId: baobabId, onBack: () {}, onRecipe: _taps.add),
    );
    expect(find.text('Baobab'), findsWidgets);
    expect(find.text('Usage traditionnel'), findsWidgets);
  });

  testWidgets('PRV-01 : conseils personnalisés', (tester) async {
    await _pump(
      tester,
      PreventionScreen(
        navigation: (
          onBack: () {},
          onRecipe: _taps.add,
          onPlant: _taps.add,
          onScan: () => _taps.add('scan'),
          onPlus: () => _taps.add('plus'),
        ),
      ),
    );
    expect(find.text('Prévention'), findsWidgets);
    expect(find.text('Scanner un repas'), findsNothing);
  });

  testWidgets('PRV-02 : sans données, invitation à scanner', (tester) async {
    await _pump(
      tester,
      PreventionScreen(
        navigation: (
          onBack: () {},
          onRecipe: _taps.add,
          onPlant: _taps.add,
          onScan: () => _taps.add('scan'),
          onPlus: () => _taps.add('plus'),
        ),
      ),
      scenario: MockScenario.firstLaunch,
    );
    expect(find.text('Des conseils faits pour toi'), findsOne);
    await tester.tap(find.text('Scanner un repas'));
    expect(_taps, ['scan']);
  });
}

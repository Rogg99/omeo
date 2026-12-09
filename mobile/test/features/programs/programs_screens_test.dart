import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/features/programs/presentation/program_day_screen.dart';
import 'package:omeo/features/programs/presentation/program_screen.dart';
import 'package:omeo/features/programs/presentation/program_week_screen.dart';
import 'package:omeo/features/programs/presentation/programs_screen.dart';
import 'package:omeo/mock/fixtures/programs_fixtures.dart';
import 'package:omeo/mock/gamification_mock.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo/mock/programs_mock.dart';

import '../auth/auth_test_app.dart';

final _taps = <String>[];

Future<void> _pump(WidgetTester tester, Widget child) async {
  await pumpWithMocks(
    tester,
    child,
    backend: instantBackend(scenario: MockScenario.plus),
    overrides: [...programsMockOverrides(), ...gamificationMockOverrides()],
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(_taps.clear);

  testWidgets('PRG-01 : programme en cours puis catalogue', (tester) async {
    await _pump(
      tester,
      ProgramsScreen(
        navigation: (
          onBack: () {},
          onProgram: (p) => _taps.add(p.id),
          onActive: () => _taps.add('day'),
        ),
      ),
    );
    expect(find.text('Programmes'), findsWidgets);
    expect(find.text('Mincir sans frustration'), findsWidgets);
    await tester.tap(find.text('Voir ma journée'));
    expect(_taps, ['day']);
  });

  testWidgets('PRG-02 : fiche programme et récompense', (tester) async {
    await _pump(
      tester,
      ProgramScreen(
        programId: glycemieProgramId,
        navigation: (
          onBack: () {},
          onStarted: () => _taps.add('started'),
          onLocked: () => _taps.add('locked'),
        ),
      ),
    );
    expect(find.text('Glycémie stable'), findsWidgets);
    expect(
      find.text('Contenu informatif. Ne remplace pas un suivi médical.'),
      findsOne,
    );
  });

  testWidgets('PRG-03 : ma journée, tâches du jour', (tester) async {
    await _pump(
      tester,
      ProgramDayScreen(
        navigation: (
          onBack: () {},
          onWeek: () => _taps.add('week'),
          onRecipe: _taps.add,
          onWorkout: _taps.add,
          onPrograms: () => _taps.add('programs'),
          onLevelUp: (_) => _taps.add('level'),
        ),
      ),
    );
    expect(find.text('Tâches du jour'), findsOne);
  });

  testWidgets('PRG-04 : semaine, arrêt confirmé', (tester) async {
    await _pump(
      tester,
      ProgramWeekScreen(
        navigation: (
          onBack: () {},
          onDay: (_) => _taps.add('day'),
          onQuit: () => _taps.add('quit'),
        ),
      ),
    );
    expect(find.text('CETTE SEMAINE'), findsOne);
    await tester.ensureVisible(find.text('Arrêter le programme'));
    await tester.tap(find.text('Arrêter le programme'));
    await tester.pumpAndSettle();
    expect(find.text('Arrêter ce programme ?'), findsOne);
    await tester.tap(find.text('Arrêter'));
    await tester.pumpAndSettle();
    expect(_taps, ['quit']);
  });
}

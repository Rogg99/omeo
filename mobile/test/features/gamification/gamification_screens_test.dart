import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/features/gamification/presentation/challenge_screen.dart';
import 'package:omeo/features/gamification/presentation/challenges_screen.dart';
import 'package:omeo/features/gamification/presentation/participation_screen.dart';
import 'package:omeo/features/gamification/presentation/points_history_screen.dart';
import 'package:omeo/features/gamification/presentation/rewards_screen.dart';
import 'package:omeo/mock/fixtures/gamification_fixtures.dart';
import 'package:omeo/mock/gamification_mock.dart';

import '../auth/auth_test_app.dart';

final _taps = <String>[];

Future<void> _pump(WidgetTester tester, Widget child) async {
  await pumpWithMocks(tester, child, overrides: gamificationMockOverrides());
  await tester.pumpAndSettle();
}

void main() {
  setUp(_taps.clear);

  testWidgets('CHA-01 : challenges actifs et à relever', (tester) async {
    await _pump(
      tester,
      ChallengesScreen(
        navigation: (
          onBack: () {},
          onParticipation: (p) => _taps.add(p.id),
          onChallenge: (c) => _taps.add(c.id),
        ),
      ),
    );
    expect(find.text('ACTIFS'), findsOne);
    expect(find.text('À RELEVER'), findsOne);
    await tester.ensureVisible(find.text('Bouger 20 minutes'));
    await tester.tap(find.text('Bouger 20 minutes'));
    expect(_taps, [bougerChallengeId]);
  });

  testWidgets('CHA-02 : challenge suivi, série et calendrier', (tester) async {
    await _pump(
      tester,
      ParticipationScreen(
        participationId: eauParticipationId,
        navigation: (
          onBack: () {},
          onLeft: () => _taps.add('left'),
          onAll: () => _taps.add('all'),
          onLevelUp: (_) => _taps.add('level'),
        ),
      ),
    );
    expect(find.text("2 L d'eau par jour"), findsWidgets);
    expect(find.text('jours de série'), findsOne);
  });

  testWidgets('challenge à relever : règle et bouton', (tester) async {
    await _pump(
      tester,
      ChallengeScreen(
        challengeId: bougerChallengeId,
        navigation: (
          onBack: () {},
          onJoined: (p) => _taps.add('joined'),
          onPlus: () => _taps.add('plus'),
        ),
      ),
    );
    expect(find.text('Bouger 20 minutes'), findsWidgets);
    expect(find.text('Relever le challenge'), findsOne);
  });

  testWidgets('REW-01 : niveau, badges et derniers points', (tester) async {
    await _pump(
      tester,
      RewardsScreen(
        navigation: (
          onBack: () {},
          onHistory: () => _taps.add('history'),
          onChallenges: () => _taps.add('challenges'),
        ),
      ),
    );
    expect(find.text('Cuisinier'), findsWidgets);
    expect(find.text('Badges'), findsOne);
  });

  testWidgets('REW-02 : historique des points', (tester) async {
    await _pump(tester, PointsHistoryScreen(onBack: () {}));
    expect(find.text('Historique des points'), findsOne);
  });
}

import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/features/gamification/data/gamification_repository.dart';
import 'package:omeo/mock/fixtures/gamification_fixtures.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:uuid/uuid.dart';

final class _GamificationState {
  _GamificationState(this.active);

  /// Participations en cours, par identifiant.
  final Map<String, Participation> active;
}

/// Challenges et récompenses simulés : Free suit un challenge à la fois,
/// Plus en suit plusieurs (dont « Zéro soda », à cocher).
final class GamificationMockRepository implements GamificationRepository {
  GamificationMockRepository(this._backend);

  final MockBackend _backend;
  static const _uuid = Uuid();

  bool get _plus =>
      _backend.scenario == MockScenario.plus ||
      _backend.scenario == MockScenario.trial;

  bool get _fresh =>
      _backend.scenario == MockScenario.firstLaunch ||
      _backend.scenario == MockScenario.emptyDay;

  _GamificationState get _state =>
      (_backend.state['gamification'] ??= _GamificationState({
            if (!_fresh) eauParticipationId: eauParticipation(),
            if (_plus && !_fresh) sodaParticipationId: sodaParticipation(),
          }))
          as _GamificationState;

  static const _notFound = ProblemFailure(status: 404, code: 'not_found');

  Set<String> get _joined => {
    for (final p in _state.active.values) p.challenge.id,
  };

  @override
  Future<List<ChallengeSummary>> listChallenges() =>
      _backend.call(() => challengesFixture(joined: _joined));

  @override
  Future<ChallengeSummary> getChallenge(String id) => _backend.call(() {
    final c = challengeFixture(id, joined: _joined.contains(id));
    if (c == null) throw _notFound;
    return c;
  });

  @override
  Future<List<Participation>> listActive() =>
      _backend.call(() => _state.active.values.toList());

  @override
  Future<Participation> getParticipation(String id) => _backend.call(() {
    if (id == succeededParticipationId) return succeededParticipation();
    final p = _state.active[id];
    if (p == null) throw _notFound;
    return p;
  });

  @override
  Future<Participation> join(String challengeId) => _backend.call(() {
    if (challengeFixture(challengeId, joined: false) == null) throw _notFound;
    if (_joined.contains(challengeId)) {
      throw const ProblemFailure(status: 409, code: 'conflict');
    }
    if (!_plus && _state.active.isNotEmpty) {
      throw const ProblemFailure(
        status: 429,
        code: ProblemCodes.quotaExceeded,
        meta: {'feature': 'challenges_active', 'upgrade': true},
      );
    }
    final p = joinedFixture(_uuid.v4(), challengeId);
    _state.active[p.id] = p;
    return p;
  });

  @override
  Future<void> leave(String participationId) => _backend.call(() {
    if (_state.active.remove(participationId) == null) throw _notFound;
  });

  @override
  Future<CheckChallengeDay200Response> checkDay(
    String participationId, {
    required DateTime date,
    required bool done,
  }) => _backend.call(() {
    if (participationId != sodaParticipationId ||
        !_state.active.containsKey(participationId)) {
      throw _notFound;
    }
    final p = sodaParticipation(today: done ? 'success' : 'failed');
    _state.active[participationId] = p;
    return CheckChallengeDay200Response(
      participation: p,
      rewards: RewardDelta(points: done ? 10 : 0),
    );
  });

  @override
  Future<RewardsOverview> getRewards() => _backend.call(rewardsFixture);

  @override
  Future<PointsPage> listPoints({String? cursor, int limit = 20}) =>
      _backend.call(() => pointsFixture(cursor));
}

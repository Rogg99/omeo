import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo_api/omeo_api.dart';

/// Une page de l'historique des points.
typedef PointsPage = ({List<PointEvent> events, String? nextCursor});

/// Challenges (validation automatique ou manuelle) et récompenses (points,
/// niveaux, badges, séries), tous calculés par l'API.
abstract interface class GamificationRepository {
  /// Catalogue des challenges.
  Future<List<ChallengeSummary>> listChallenges();

  Future<ChallengeSummary> getChallenge(String id);

  /// Mes participations en cours.
  Future<List<Participation>> listActive();

  Future<Participation> getParticipation(String id);

  /// Rejoint un challenge (Free : un seul actif, 429 `quota_exceeded`).
  Future<Participation> join(String challengeId);

  Future<void> leave(String participationId);

  /// Coche un jour d'un challenge à validation manuelle.
  Future<CheckChallengeDay200Response> checkDay(
    String participationId, {
    required DateTime date,
    required bool done,
  });

  Future<RewardsOverview> getRewards();

  Future<PointsPage> listPoints({String? cursor, int limit = 20});
}

/// Implémentation sur l'API réelle.
final class GamificationApiRepository implements GamificationRepository {
  const GamificationApiRepository(this._challenges, this._rewards);

  final ChallengesApi _challenges;
  final RewardsApi _rewards;

  @override
  Future<List<ChallengeSummary>> listChallenges() =>
      guardApi(_challenges.listChallenges);

  @override
  Future<ChallengeSummary> getChallenge(String id) =>
      guardApi(() => _challenges.getChallenge(id: id));

  @override
  Future<List<Participation>> listActive() =>
      guardApi(() => _challenges.listMyChallenges(status: 'active'));

  @override
  Future<Participation> getParticipation(String id) =>
      guardApi(() => _challenges.getMyChallenge(id: id));

  @override
  Future<Participation> join(String challengeId) =>
      guardApi(() => _challenges.joinChallenge(id: challengeId));

  @override
  Future<void> leave(String participationId) =>
      guardApi(() => _challenges.leaveChallenge(id: participationId));

  @override
  Future<CheckChallengeDay200Response> checkDay(
    String participationId, {
    required DateTime date,
    required bool done,
  }) => guardApi(
    () => _challenges.checkChallengeDay(
      id: participationId,
      date: date,
      checkChallengeDayRequest: CheckChallengeDayRequest(done: done),
    ),
  );

  @override
  Future<RewardsOverview> getRewards() => guardApi(_rewards.getRewards);

  @override
  Future<PointsPage> listPoints({String? cursor, int limit = 20}) async {
    final page = await guardApi(
      () => _rewards.listPointEvents(cursor: cursor, limit: limit),
    );
    return (events: page.results, nextCursor: page.nextCursor);
  }
}

/// Dépôt des challenges et récompenses. Le flavor mock le remplace par sa
/// version simulée.
final gamificationRepositoryProvider = Provider<GamificationRepository>((ref) {
  final api = ref.watch(omeoApiProvider);
  return GamificationApiRepository(
    api.getChallengesApi(),
    api.getRewardsApi(),
  );
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo/core/offline/read_cache.dart';
import 'package:omeo/features/gamification/data/gamification_repository.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';

/// Catalogue des challenges (CHA-01).
final FutureProvider<List<ChallengeSummary>> challengesProvider =
    FutureProvider.autoDispose(
      (ref) => cachedLoad(
        ref,
        () => ref.watch(gamificationRepositoryProvider).listChallenges(),
      ),
    );

/// Mes challenges en cours (CHA-01).
final FutureProvider<List<Participation>> activeChallengesProvider =
    FutureProvider.autoDispose(
      (ref) => cachedLoad(
        ref,
        () => ref.watch(gamificationRepositoryProvider).listActive(),
      ),
    );

/// Un challenge du catalogue.
// Le type d'une famille de providers n'est pas exporté par Riverpod 3.
// ignore: specify_nonobvious_property_types
final challengeProvider = FutureProvider.autoDispose
    .family<ChallengeSummary, String>(
      (ref, id) => cachedLoad(
        ref,
        () => ref.watch(gamificationRepositoryProvider).getChallenge(id),
      ),
    );

/// Une participation (CHA-02 à CHA-04).
// ignore: specify_nonobvious_property_types
final participationProvider = FutureProvider.autoDispose
    .family<Participation, String>(
      (ref, id) => cachedLoad(
        ref,
        () => ref.watch(gamificationRepositoryProvider).getParticipation(id),
      ),
    );

/// Récompenses (REW-01).
final FutureProvider<RewardsOverview> rewardsProvider =
    FutureProvider.autoDispose(
      (ref) => cachedLoad(
        ref,
        () => ref.watch(gamificationRepositoryProvider).getRewards(),
      ),
    );

/// Le quota « un challenge à la fois » (Free) est-il atteint ?
bool isChallengeLimit(ApiFailure e) =>
    e is ProblemFailure &&
    e.code == ProblemCodes.quotaExceeded &&
    e.meta['feature'] == 'challenges_active';

/// Écritures des challenges. Les refus passent par le bus global, sauf la
/// limite d'un challenge en Free, présentée par l'écran (CHA-05).
class ChallengeActions {
  ChallengeActions(this._ref);

  final Ref _ref;

  GamificationRepository get _repo => _ref.read(gamificationRepositoryProvider);

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiFailure catch (e) {
      if (!isChallengeLimit(e)) _ref.read(globalErrorBusProvider).report(e);
      rethrow;
    }
  }

  void _refresh() => _ref
    ..invalidate(activeChallengesProvider)
    ..invalidate(challengesProvider)
    ..invalidate(challengeProvider)
    ..invalidate(participationProvider)
    ..invalidate(rewardsProvider);

  Future<Participation> join(String challengeId) async {
    final p = await _guard(() => _repo.join(challengeId));
    _refresh();
    return p;
  }

  /// CHA-05 : abandonne le challenge en cours puis rejoint le nouveau.
  Future<Participation> replace({
    required String current,
    required String challengeId,
  }) async {
    await _guard(() => _repo.leave(current));
    return join(challengeId);
  }

  Future<void> leave(String participationId) async {
    await _guard(() => _repo.leave(participationId));
    _refresh();
  }

  /// Coche la journée (validation manuelle) ; renvoie les points gagnés.
  Future<RewardDelta> checkDay(
    String participationId, {
    required DateTime date,
    required bool done,
  }) async {
    final result = await _guard(
      () => _repo.checkDay(participationId, date: date, done: done),
    );
    _refresh();
    return result.rewards;
  }
}

final Provider<ChallengeActions> challengeActionsProvider = Provider(
  ChallengeActions.new,
);

/// Historique des points, chargé page par page (REW-04).
class PointsHistory extends AsyncNotifier<PointsPage> {
  bool _loadingMore = false;

  @override
  Future<PointsPage> build() =>
      ref.watch(gamificationRepositoryProvider).listPoints();

  Future<void> loadMore() async {
    final current = state.value;
    final cursor = current?.nextCursor;
    if (current == null || cursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await ref
          .read(gamificationRepositoryProvider)
          .listPoints(cursor: cursor);
      state = AsyncData((
        events: [...current.events, ...next.events],
        nextCursor: next.nextCursor,
      ));
    } on ApiFailure catch (e) {
      ref.read(globalErrorBusProvider).report(e);
    } finally {
      _loadingMore = false;
    }
  }
}

final AsyncNotifierProvider<PointsHistory, PointsPage> pointsHistoryProvider =
    AsyncNotifierProvider.autoDispose<PointsHistory, PointsPage>(
      PointsHistory.new,
    );

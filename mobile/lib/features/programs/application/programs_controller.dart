import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo/core/offline/read_cache.dart';
import 'package:omeo/features/programs/data/programs_repository.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';

/// Catalogue filtré par objectif (PRG-01).
// Le type d'une famille de providers n'est pas exporté par Riverpod 3.
// ignore: specify_nonobvious_property_types
final programsProvider = FutureProvider.autoDispose
    .family<List<ProgramSummary>, Goal?>(
      (ref, goal) => cachedLoad(
        ref,
        () => ref.watch(programsRepositoryProvider).listPrograms(goal: goal),
      ),
    );

/// Fiche d'un programme (PRG-02).
// ignore: specify_nonobvious_property_types
final programProvider = FutureProvider.autoDispose
    .family<ProgramDetail, String>(
      (ref, id) => cachedLoad(
        ref,
        () => ref.watch(programsRepositoryProvider).getProgram(id),
      ),
    );

/// Programme actif pour un jour (`null` : aujourd'hui), ou `null` si aucun.
// ignore: specify_nonobvious_property_types
final activeProgramProvider = FutureProvider.autoDispose
    .family<Enrollment?, DateTime?>(
      (ref, date) => cachedLoad(
        ref,
        () => ref.watch(programsRepositoryProvider).getActive(date: date),
      ),
    );

/// Écritures des programmes. Les refus de l'API passent par le bus global,
/// sauf le conflit (409) d'un autre programme actif, géré par l'écran.
class ProgramActions {
  ProgramActions(this._ref);

  final Ref _ref;

  ProgramsRepository get _repo => _ref.read(programsRepositoryProvider);

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiFailure catch (e) {
      if (!(e is ProblemFailure && e.status == 409)) {
        _ref.read(globalErrorBusProvider).report(e);
      }
      rethrow;
    }
  }

  void _refresh() => _ref
    ..invalidate(activeProgramProvider)
    ..invalidate(programsProvider)
    ..invalidate(programProvider);

  Future<Enrollment> enroll(String id, {bool replace = false}) async {
    final enrollment = await _guard(() => _repo.enroll(id, replace: replace));
    _refresh();
    return enrollment;
  }

  Future<void> quit() async {
    await _guard(_repo.quit);
    _refresh();
  }

  /// Coche une tâche manuelle ; renvoie les points gagnés.
  Future<RewardDelta> checkTask(
    String taskId, {
    required bool done,
    DateTime? date,
  }) async {
    final result = await _guard(
      () => _repo.checkTask(taskId, done: done, date: date),
    );
    _ref.invalidate(activeProgramProvider);
    return result.rewards;
  }
}

final Provider<ProgramActions> programActionsProvider = Provider(
  ProgramActions.new,
);

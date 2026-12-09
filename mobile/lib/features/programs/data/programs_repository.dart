import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo_api/omeo_api.dart';

/// Programmes de plusieurs semaines (Plus) : un seul actif à la fois.
abstract interface class ProgramsRepository {
  Future<List<ProgramSummary>> listPrograms({Goal? goal});

  Future<ProgramDetail> getProgram(String id);

  /// Programme actif pour [date] (aujourd'hui par défaut), ou `null` si
  /// aucun n'est en cours.
  Future<Enrollment?> getActive({DateTime? date});

  /// Commence un programme ; [replace] arrête celui qui est en cours.
  Future<Enrollment> enroll(String id, {bool replace = false});

  Future<void> quit();

  /// Coche ou décoche une tâche manuelle ; l'API recalcule l'avancement.
  Future<CheckProgramTask200Response> checkTask(
    String taskId, {
    required bool done,
    DateTime? date,
  });
}

/// Implémentation sur l'API réelle.
final class ProgramsApiRepository implements ProgramsRepository {
  const ProgramsApiRepository(this._api);

  final ProgramsApi _api;

  @override
  Future<List<ProgramSummary>> listPrograms({Goal? goal}) =>
      guardApi(() => _api.listPrograms(goal: goal));

  @override
  Future<ProgramDetail> getProgram(String id) =>
      guardApi(() => _api.getProgram(id: id));

  @override
  Future<Enrollment?> getActive({DateTime? date}) async {
    try {
      return await guardApi(() => _api.getActiveProgram(date: date));
    } on ProblemFailure catch (e) {
      if (e.status == 404) return null;
      rethrow;
    }
  }

  @override
  Future<Enrollment> enroll(String id, {bool replace = false}) => guardApi(
    () => _api.enrollProgram(
      id: id,
      enrollProgramRequest: EnrollProgramRequest(replace: replace),
    ),
  );

  @override
  Future<void> quit() => guardApi(_api.quitProgram);

  @override
  Future<CheckProgramTask200Response> checkTask(
    String taskId, {
    required bool done,
    DateTime? date,
  }) => guardApi(
    () => _api.checkProgramTask(
      id: taskId,
      checkProgramTaskRequest: CheckProgramTaskRequest(done: done, date: date),
    ),
  );
}

/// Dépôt des programmes. Le flavor mock le remplace par sa version simulée.
final programsRepositoryProvider = Provider<ProgramsRepository>(
  (ref) => ProgramsApiRepository(ref.watch(omeoApiProvider).getProgramsApi()),
);

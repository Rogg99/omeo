import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/features/programs/data/programs_repository.dart';
import 'package:omeo/mock/fixtures/programs_fixtures.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo_api/omeo_api.dart';

final class _ProgramsState {
  _ProgramsState({required this.activeId});

  String? activeId;
  bool manualDone = false;
}

/// Programmes simulés : Plus et l'essai suivent « Mincir sans frustration »,
/// Free voit le catalogue verrouillé.
final class ProgramsMockRepository implements ProgramsRepository {
  ProgramsMockRepository(this._backend);

  final MockBackend _backend;

  bool get _plus =>
      _backend.scenario == MockScenario.plus ||
      _backend.scenario == MockScenario.trial;

  _ProgramsState get _state =>
      (_backend.state['programs'] ??= _ProgramsState(
            activeId: _plus ? mincirProgramId : null,
          ))
          as _ProgramsState;

  static const _notFound = ProblemFailure(status: 404, code: 'not_found');
  static const _planRequired = ProblemFailure(
    status: 403,
    code: ProblemCodes.planRequired,
    meta: {'feature': 'programs'},
  );

  @override
  Future<List<ProgramSummary>> listPrograms({Goal? goal}) => _backend.call(
    () => programsFixture(plus: _plus, activeId: _state.activeId, goal: goal),
  );

  @override
  Future<ProgramDetail> getProgram(String id) => _backend.call(() {
    final p = programFixture(id, plus: _plus, activeId: _state.activeId);
    if (p == null) throw _notFound;
    return p;
  });

  Enrollment? _active() {
    final id = _state.activeId;
    if (id == null) return null;
    return enrollmentFixture(
      programId: id,
      manualDone: _state.manualDone,
      dayIndex: id == mincirProgramId ? 12 : 1,
      percent: id == mincirProgramId ? 43 : 0,
    );
  }

  @override
  Future<Enrollment?> getActive({DateTime? date}) => _backend.call(_active);

  @override
  Future<Enrollment> enroll(String id, {bool replace = false}) =>
      _backend.call(() {
        if (!_plus) throw _planRequired;
        if (programFixture(id, plus: true, activeId: null) == null) {
          throw _notFound;
        }
        if (_state.activeId != null && _state.activeId != id && !replace) {
          throw const ProblemFailure(status: 409, code: 'conflict');
        }
        _state
          ..activeId = id
          ..manualDone = false;
        return _active()!;
      });

  @override
  Future<void> quit() => _backend.call(() {
    _state.activeId = null;
  });

  @override
  Future<CheckProgramTask200Response> checkTask(
    String taskId, {
    required bool done,
    DateTime? date,
  }) => _backend.call(() {
    if (_state.activeId == null || taskId != manualTaskId) throw _notFound;
    _state.manualDone = done;
    return CheckProgramTask200Response(
      enrollment: _active()!,
      rewards: RewardDelta(points: done ? 5 : 0),
    );
  });
}

import 'package:omeo/mock/fixtures/activity_fixtures.dart';
import 'package:omeo/mock/fixtures/content_fixtures.dart';
import 'package:omeo_api/omeo_api.dart';

/// Programmes des maquettes (06-programmes.js). Avancement et assiduité sont
/// ceux que l'API renverrait.

const mincirProgramId = '5f607182-0009-4000-8000-000000000001';
const glycemieProgramId = '5f607182-0009-4000-8000-000000000002';
const masseProgramId = '5f607182-0009-4000-8000-000000000003';
const selProgramId = '5f607182-0009-4000-8000-000000000004';

/// Inscription en cours (même identifiant que l'accueil).
const mincirEnrollmentId = '7d3c9a52-3a8e-4c5b-9b8e-1f2a3b4c5d6e';

const _media = 'https://media.mock.omeo';

String _d(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

const List<(String, String, String, int, String, String)> _programs = [
  (
    mincirProgramId,
    'Mincir sans frustration',
    'lose_weight',
    4,
    'gombo',
    'Perdre du poids en gardant tes plats préférés.',
  ),
  (
    glycemieProgramId,
    'Glycémie stable',
    'prevent_diabetes',
    4,
    'fonio',
    'Apprends à composer des assiettes qui évitent les pics de sucre, avec '
        'les plats que tu manges déjà.',
  ),
  (
    masseProgramId,
    'Prise de masse locale',
    'gain_muscle',
    6,
    'poisson',
    'Des protéines locales et des séances progressives.',
  ),
  (
    selProgramId,
    'Moins de sel, plus de goût',
    'prevent_hypertension',
    3,
    'gombo',
    'Réduire le sel sans perdre le goût de ta cuisine.',
  ),
];

Map<String, Object?> _summaryJson(
  (String, String, String, int, String, String) p, {
  required bool plus,
  required String? activeId,
}) => {
  'id': p.$1,
  'name': p.$2,
  'description': p.$6,
  'goal': p.$3,
  'weeks': p.$4,
  'cover': {'url': '$_media/programs/${p.$5}.jpg'},
  'locked': !plus,
  'is_active': p.$1 == activeId,
};

/// Catalogue (GET /programs), filtré par objectif comme le ferait l'API.
List<ProgramSummary> programsFixture({
  required bool plus,
  required String? activeId,
  Goal? goal,
}) => [
  for (final p in _programs)
    if (goal == null || p.$3 == goal.value)
      ProgramSummary.fromJson(
        _summaryJson(p, plus: plus, activeId: activeId),
      ),
];

Map<String, Object?> _task(
  String id,
  String label,
  String validation, {
  required bool done,
}) => {'id': id, 'label': label, 'validation': validation, 'done': done};

Map<String, Object?> _day(
  int index,
  DateTime date,
  String status, {
  bool manualDone = false,
}) => {
  'day_index': index,
  'date': _d(date),
  'status': status,
  'tip':
      'Commence ton repas par les légumes : les fibres ralentissent '
      "l'absorption des sucres du riz ou du foufou.",
  'workout': workoutSummariesJson(
    plus: true,
  ).firstWhere((w) => w['id'] == renfoDuSoirId),
  'suggested_recipes': [
    recipeSummaryJson(sauceGomboRecipeId, plus: true),
    recipeSummaryJson(yassaRecipeId, plus: true),
  ],
  'tasks': [
    _task(
      '6a7b8c9d-000a-4000-8000-000000000001',
      'Enregistrer 3 repas',
      'auto',
      done: status != 'upcoming',
    ),
    _task(
      '6a7b8c9d-000a-4000-8000-000000000002',
      "Boire 2 L d'eau",
      'auto',
      done: status == 'done' || status == 'today',
    ),
    _task(
      '6a7b8c9d-000a-4000-8000-000000000003',
      'Pas de boisson sucrée',
      'manual',
      done: status == 'done' || (status == 'today' && manualDone),
    ),
  ],
};

/// Identifiant de la tâche manuelle du jour.
const manualTaskId = '6a7b8c9d-000a-4000-8000-000000000003';

/// Fiche (GET /programs/{id}) : aperçu des premiers jours et récompense.
ProgramDetail? programFixture(
  String id, {
  required bool plus,
  required String? activeId,
}) {
  final p = _programs.where((p) => p.$1 == id).firstOrNull;
  if (p == null) return null;
  final start = _today();
  return ProgramDetail.fromJson({
    ..._summaryJson(p, plus: plus, activeId: activeId),
    'days_preview': [
      for (var i = 0; i < 3; i++)
        _day(i + 1, start.add(Duration(days: i)), 'upcoming'),
    ],
    'rewards': {
      'points': 300,
      'badge': {'id': '7a8b9c0d-persev', 'name': 'Persévérant'},
    },
  });
}

/// Inscription active (GET /me/program) : jour 12 sur 28, 43 %.
/// [completed] renvoie le bilan de fin (PRG-06).
Enrollment enrollmentFixture({
  String programId = mincirProgramId,
  bool manualDone = false,
  bool completed = false,
  int dayIndex = 12,
  int percent = 43,
}) {
  final p = _programs.firstWhere((p) => p.$1 == programId);
  final today = _today();
  final monday = today.subtract(Duration(days: today.weekday - 1));
  const statuses = ['done', 'done', 'partial', 'missed'];
  final week = [
    for (var i = 0; i < 7; i++)
      _day(
        dayIndex - (today.weekday - 1) + i,
        monday.add(Duration(days: i)),
        i < today.weekday - 1
            ? statuses[i % statuses.length]
            : i == today.weekday - 1
            ? 'today'
            : 'upcoming',
        manualDone: manualDone,
      ),
  ];
  return Enrollment.fromJson({
    'id': mincirEnrollmentId,
    'program': _summaryJson(p, plus: true, activeId: p.$1),
    'status': completed ? 'completed' : 'active',
    'started_on': _d(today.subtract(Duration(days: dayIndex - 1))),
    'day_index': dayIndex,
    'percent': completed ? 100 : percent,
    'assiduity_percent': 86,
    'today': week[today.weekday - 1],
    'week': week,
  });
}

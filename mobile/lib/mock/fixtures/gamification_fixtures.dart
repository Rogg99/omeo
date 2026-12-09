import 'package:omeo_api/omeo_api.dart';

/// Challenges et récompenses des maquettes (06-programmes.js). Séries, taux
/// et points sont ceux que l'API renverrait.

const eauChallengeId = '6f708192-0007-4000-8000-000000000001';
const pasChallengeId = '6f708192-0007-4000-8000-000000000002';
const assietteChallengeId = '6f708192-0007-4000-8000-000000000003';
const bougerChallengeId = '6f708192-0007-4000-8000-000000000004';
const sodaChallengeId = '6f708192-0007-4000-8000-000000000005';

/// Participation « 2 L d'eau par jour » (même identifiant que l'accueil).
const eauParticipationId = '0b1c2d3e-4f50-4617-8899-aabbccddeeff';

/// Participation manuelle « Zéro soda » (Plus).
const sodaParticipationId = '0b1c2d3e-4f50-4617-8899-aabbccddee01';

/// Participation réussie (CHA-04).
const succeededParticipationId = '0b1c2d3e-4f50-4617-8899-aabbccddee02';

String _d(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

typedef _Challenge = ({
  String id,
  String name,
  int days,
  String rule,
  String validation,
  String badge,
});

const List<_Challenge> _challenges = [
  (
    id: eauChallengeId,
    name: "2 L d'eau par jour",
    days: 14,
    rule: "Boire 2 L d'eau",
    validation: 'auto',
    badge: 'Bien hydraté',
  ),
  (
    id: pasChallengeId,
    name: '8 000 pas',
    days: 14,
    rule: 'validé via Health Connect',
    validation: 'auto',
    badge: 'Marcheur',
  ),
  (
    id: assietteChallengeId,
    name: 'Assiette équilibrée',
    days: 21,
    rule: 'un repas riche en protéines',
    validation: 'auto',
    badge: 'Équilibré',
  ),
  (
    id: bougerChallengeId,
    name: 'Bouger 20 minutes',
    days: 7,
    rule: 'séance ou activité',
    validation: 'auto',
    badge: 'En mouvement',
  ),
  (
    id: sodaChallengeId,
    name: 'Zéro soda',
    days: 30,
    rule: 'Éviter les boissons sucrées',
    validation: 'manual',
    badge: 'Sans soda',
  ),
];

Map<String, Object?> _summaryJson(_Challenge c, {required bool joined}) => {
  'id': c.id,
  'name': c.name,
  'duration_days': c.days,
  'rule_label': c.rule,
  'validation': c.validation,
  'success_threshold_percent': 80,
  'points': 100,
  'badge': {'id': '${c.id}-b', 'name': c.badge},
  'joined': joined,
};

/// Catalogue (GET /challenges).
List<ChallengeSummary> challengesFixture({required Set<String> joined}) => [
  for (final c in _challenges)
    ChallengeSummary.fromJson(_summaryJson(c, joined: joined.contains(c.id))),
];

ChallengeSummary? challengeFixture(String id, {required bool joined}) {
  final c = _challenges.where((c) => c.id == id).firstOrNull;
  return c == null
      ? null
      : ChallengeSummary.fromJson(_summaryJson(c, joined: joined));
}

/// Participation : [dayIndex] jour en cours, [results] statut des jours
/// passés (success ou failed), le reste à venir.
Participation participationFixture({
  required String id,
  required String challengeId,
  required int dayIndex,
  required List<String> results,
  required String todayStatus,
  required int streak,
  required int successRate,
  String status = 'active',
  num? todayProgress,
  String? todayLabel,
}) {
  final c = _challenges.firstWhere((c) => c.id == challengeId);
  final start = _today().subtract(Duration(days: dayIndex - 1));
  return Participation.fromJson({
    'id': id,
    'challenge': _summaryJson(c, joined: true),
    'status': status,
    'started_on': _d(start),
    'ends_on': _d(start.add(Duration(days: c.days - 1))),
    'success_rate_percent': successRate,
    'streak': streak,
    if (status == 'active')
      'today': {
        'participation_id': id,
        'name': c.name,
        'day_index': dayIndex,
        'duration_days': c.days,
        'today_status': todayStatus,
        'today_progress': ?todayProgress,
        'today_label': ?todayLabel,
        'can_check': c.validation == 'manual' && todayStatus == 'pending',
      },
    'days': [
      for (var i = 0; i < c.days; i++)
        {
          'date': _d(start.add(Duration(days: i))),
          'status': i < results.length
              ? results[i]
              : i == dayIndex - 1
              ? todayStatus
              : 'upcoming',
        },
    ],
  });
}

/// « 2 L d'eau par jour » : jour 5 sur 14, série de 4.
Participation eauParticipation() => participationFixture(
  id: eauParticipationId,
  challengeId: eauChallengeId,
  dayIndex: 5,
  results: ['success', 'success', 'success', 'failed'],
  todayStatus: 'pending',
  streak: 4,
  successRate: 75,
  todayProgress: 0.63,
  todayLabel: "1,25 L / 2 L aujourd'hui",
);

/// « Zéro soda » : jour 9 sur 30, à cocher ; [today] après validation.
Participation sodaParticipation({String today = 'pending'}) =>
    participationFixture(
      id: sodaParticipationId,
      challengeId: sodaChallengeId,
      dayIndex: 9,
      results: List.filled(8, 'success'),
      todayStatus: today,
      streak: today == 'success' ? 9 : 8,
      successRate: 100,
    );

/// Challenge réussi (CHA-04).
Participation succeededParticipation() => participationFixture(
  id: succeededParticipationId,
  challengeId: eauChallengeId,
  dayIndex: 14,
  results: [
    ...List.filled(6, 'success'),
    'failed',
    ...List.filled(7, 'success'),
  ],
  todayStatus: 'success',
  streak: 7,
  successRate: 93,
  status: 'succeeded',
);

/// Nouvelle participation (POST /challenges/{id}/join).
Participation joinedFixture(String id, String challengeId) =>
    participationFixture(
      id: id,
      challengeId: challengeId,
      dayIndex: 1,
      results: const [],
      todayStatus: 'pending',
      streak: 0,
      successRate: 0,
    );

Map<String, Object?> _badge(
  String code,
  String name,
  String family,
  String state,
  int percent, {
  String? label,
  String? description,
}) => {
  'badge': {'id': '7a8b9c0d-$code', 'code': code, 'name': name},
  'family': family,
  'description': ?description,
  'state': state,
  'progress_percent': percent,
  'progress_label': ?label,
};

/// Récompenses (GET /me/rewards) : niveau 4 « Cuisinier ».
RewardsOverview rewardsFixture() => RewardsOverview.fromJson({
  'level': {'rank': 4, 'name': 'Cuisinier', 'min_points': 600},
  'next_level': {'rank': 5, 'name': 'Chef de partie', 'min_points': 1000},
  'total_points': 640,
  'points_to_next': 360,
  'progress_percent': 64,
  'week_points': 185,
  'streak': 12,
  'best_streak': 21,
  'badges_earned': [
    _badge('streak_7', '7 jours', 'streak', 'earned', 100),
    _badge('hydrated', 'Hydraté', 'water', 'earned', 100),
    _badge('first_scan', '1er scan', 'meals', 'earned', 100),
    _badge('curious', 'Curieux', 'content', 'earned', 100),
  ],
  'badges_next': [
    _badge(
      'streak_30',
      '30 jours',
      'streak',
      'in_progress',
      40,
      label: '12 / 30 jours',
    ),
    _badge(
      'walker',
      'Marcheur',
      'activity',
      'in_progress',
      70,
      label: '7 / 10 jours',
      description:
          "Atteindre ton objectif de pas 10 jours (pas forcément d'affilée).",
    ),
    _badge('challenger', 'Challenger', 'challenges', 'locked', 0),
    _badge('sponsor', 'Parrain', 'referral', 'locked', 0),
  ],
});

/// Historique des points (GET /me/points), page par page.
({List<PointEvent> events, String? nextCursor}) pointsFixture(String? cursor) {
  final today = DateTime.now();
  final yesterday = today.subtract(const Duration(days: 1));
  Map<String, Object?> e(
    int i,
    String action,
    String label,
    int pts,
    DateTime d,
  ) => {
    'id': '8b9c0d1e-0008-4000-8000-00000000000$i',
    'action': action,
    'label': label,
    'points': pts,
    'date': d.toUtc().toIso8601String(),
  };
  final all = [
    e(1, 'meal', 'Repas enregistré', 10, today),
    e(2, 'meal', 'Repas enregistré', 10, today),
    e(3, 'feedback', 'Avis donné sur une analyse', 5, today),
    e(4, 'workout', 'Séance guidée terminée', 30, today),
    e(5, 'full_day', 'Journée complète', 20, yesterday),
    e(6, 'calorie_goal', 'Objectif calorique respecté', 20, yesterday),
    e(7, 'water_goal', "Objectif d'eau atteint", 10, yesterday),
    e(8, 'weight', 'Pesée enregistrée', 5, yesterday),
  ];
  final page = cursor == null ? all.take(5) : all.skip(5);
  return (
    events: [for (final j in page) PointEvent.fromJson(j)],
    nextCursor: cursor == null ? 'page-2' : null,
  );
}

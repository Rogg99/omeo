import 'dart:typed_data';

import 'package:omeo_annot/features/review/offline_store.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';

AnnotationCard card(String id, {String label = 'Ndolé'}) => AnnotationCard(
  analysisId: id,
  photoUrl: 'https://photos.test/$id.jpg',
  thumbUrl: 'https://photos.test/$id-t.jpg',
  predicted: AnnotationCardPredicted(
    key: 'ndole',
    label: label,
    confidencePercent: 42,
  ),
  alternatives: [
    AnnotationCardAlternativesInner(
      key: 'eru',
      label: 'Eru',
      probabilityPercent: 30,
    ),
  ],
  items: [
    AnnotationIngredient(foodId: 'f-leaves', label: 'Feuilles', grams: 180),
  ],
);

/// Dépôt en mémoire : file fixe, avis enregistrés, échecs programmables.
class FakeAnnotRepository implements AnnotRepository {
  FakeAnnotRepository({List<AnnotationCard>? cards})
    : cards = cards ?? [card('a1'), card('a2'), card('a3')];

  List<AnnotationCard> cards;
  final reviews = <(String, AnnotationReviewInput)>[];

  /// Échecs à lever, dans l'ordre, aux prochains envois d'avis.
  final reviewFailures = <ApiFailure>[];
  ApiFailure? queueFailure;
  int queueCalls = 0;

  @override
  Future<List<AnnotationCard>> queue({String? dish}) async {
    queueCalls++;
    if (queueFailure case final failure?) throw failure;
    return cards;
  }

  /// Retours de contrôle renvoyés par l'API, par analyse.
  final controls = <String, AnnotationReviewControl>{};

  @override
  Future<AnnotationReview> review(
    String analysisId,
    AnnotationReviewInput input,
  ) async {
    if (reviewFailures.isNotEmpty) throw reviewFailures.removeAt(0);
    reviews.add((analysisId, input));
    return AnnotationReview(
      analysisId: analysisId,
      verdict: input.verdict,
      correctedDishKey: input.correctedDishKey,
      control: controls[analysisId],
    );
  }

  @override
  Future<List<AnnotationFoodsItemsInner>> foods(String analysisId) async => [
    AnnotationFoodsItemsInner(
      foodId: 'f-peanut',
      label: 'Arachide',
      category: 'other',
      grams: 40,
    ),
  ];

  AnnotatorStats statsValue = annotatorStats();
  final statsTimezones = <String>[];

  @override
  Future<AnnotatorStats> stats({required String tz}) async {
    statsTimezones.add(tz);
    return statsValue;
  }

  AnnotatorPayoutMethod payoutValue = AnnotatorPayoutMethod(
    country: 'CM',
    operators: const ['mtn_momo', 'orange_money'],
    operator_: 'orange_money',
    phoneMasked: '+237 ••• ••• 821',
    holderName: 'Awa Ngono',
    legalName: 'Awa Ngono',
    verified: true,
    pendingVerification: false,
  );
  final payoutInputs = <AnnotatorPayoutMethodInput>[];
  final payoutCodes = <String>[];

  @override
  Future<AnnotatorPayoutMethod> payoutMethod() async => payoutValue;

  @override
  Future<AnnotatorPayoutMethod> setPayoutMethod(
    AnnotatorPayoutMethodInput input,
  ) async {
    payoutInputs.add(input);
    return payoutValue = _payout(verified: false, pending: true);
  }

  @override
  Future<AnnotatorPayoutMethod> verifyPayout(String code) async {
    payoutCodes.add(code);
    if (code != '123456') {
      throw const ProblemFailure(status: 400, code: 'invalid_code');
    }
    profile = annotatorProfile();
    return payoutValue = _payout(verified: true, pending: false);
  }

  @override
  Future<AnnotatorPayoutMethod> resendPayoutCode() async => payoutValue;

  AnnotatorPayoutMethod _payout({
    required bool verified,
    required bool pending,
  }) => AnnotatorPayoutMethod(
    country: 'CM',
    operators: const ['mtn_momo', 'orange_money'],
    operator_: 'orange_money',
    phoneMasked: verified ? '+237 ••• ••• 821' : null,
    holderName: 'Awa Ngono',
    legalName: 'Awa Ngono',
    verified: verified,
    pendingVerification: pending,
  );

  AnnotatorPayroll payrollValue = AnnotatorPayroll(
    currency: AnnotatorPayrollCurrencyEnum.USD,
    rateCents: 2,
    minPayoutCents: 100,
    week: AnnotatorPayrollWeek(
      start: DateTime(2026, 12, 28),
      end: DateTime(2027, 1, 3),
      correct: 34,
      pending: 5,
      notCounted: 3,
      earnedCents: 68,
    ),
    carriedCents: 62,
    statements: [
      AnnotatorPayrollStatement(
        weekStart: DateTime(2026, 12, 21),
        weekEnd: DateTime(2026, 12, 27),
        correctCount: 137,
        earnedCents: 274,
        carriedInCents: 0,
        adjustmentCents: 0,
        totalCents: 274,
        status: PayrollStatementStatus.toPay,
      ),
    ],
  );

  @override
  Future<AnnotatorPayroll> payroll() async => payrollValue;

  List<AnnotatorWarning> warningsValue = [];
  int warningsRead = 0;

  @override
  Future<AnnotatorWarnings> warnings() async => AnnotatorWarnings(
    warnings: warningsValue,
    unreadCount: warningsValue.where((w) => !w.read).length,
  );

  @override
  Future<void> markWarningsRead() async {
    warningsRead++;
    warningsValue = [
      for (final w in warningsValue)
        AnnotatorWarning(
          id: w.id,
          kind: w.kind,
          params: w.params,
          read: true,
          createdAt: w.createdAt,
        ),
    ];
  }

  /// Codes d'erreur à lever, dans l'ordre, aux prochaines photos de terrain.
  final fieldFailures = <ApiFailure>[];
  final fieldPhotos = <(String, AnnotationPortion?, String)>[];
  int consentGrants = 0;

  @override
  Future<AnnotationFieldPhoto> fieldPhoto({
    required Uint8List jpeg,
    required String dishKey,
    required String idempotencyKey,
    AnnotationPortion? portion,
  }) async {
    if (fieldFailures.isNotEmpty) throw fieldFailures.removeAt(0);
    fieldPhotos.add((dishKey, portion, idempotencyKey));
    return AnnotationFieldPhoto(
      analysisId: 'field-1',
      dishKey: dishKey,
      dishLabel: dishKey,
    );
  }

  @override
  Future<void> grantPhotoConsent() async => consentGrants++;

  List<AnnotationDispute> disputes = [dispute('d1')];
  final decisions = <(String, AnnotationDecisionInput)>[];

  @override
  Future<List<AnnotationDispute>> arbitration() async => disputes;

  @override
  Future<AnnotationDecision> decide(
    String analysisId,
    AnnotationDecisionInput input,
  ) async {
    decisions.add((analysisId, input));
    disputes = [
      for (final d in disputes)
        if (d.analysisId != analysisId) d,
    ];
    return AnnotationDecision(
      analysisId: analysisId,
      status: AnnotationDecisionStatusEnum.verified,
      verdictKey: input.dishKey,
    );
  }

  @override
  Future<AnnotationCandidates> candidates(String predictedKey) async =>
      AnnotationCandidates(
        items: [
          AnnotationCandidatesItemsInner(
            key: 'okok',
            name: 'Okok',
            family: AnnotationDishFamily.sauce,
          ),
          AnnotationCandidatesItemsInner(
            key: 'koki',
            name: 'Koki',
            family: AnnotationDishFamily.fritter,
          ),
        ],
        families: [AnnotationDishFamily.sauce, AnnotationDishFamily.fritter],
      );

  @override
  Future<Tokens> login({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> logout() async {}

  Annotator profile = annotatorProfile();

  @override
  Future<Annotator> annotator() async => profile;

  @override
  Future<Annotator> acceptInvitation(String code) => throw UnimplementedError();

  final dishRequests = <(String, String, String)>[];

  @override
  Future<AnnotationDishes> dishes({
    required String period,
    required String tz,
  }) async {
    dishRequests.add(('*', period, tz));
    return AnnotationDishes(
      period: period == 'week'
          ? AnnotationDishesPeriodEnum.week
          : AnnotationDishesPeriodEnum.day,
      items: [
        summary('ndole', 'Ndolé', state: AnnotationDishState.disputed),
        summary('soya', 'Soya', reviews: 1, isNew: true),
      ],
      aiAccuracyPercent: 62,
      aiAccuracyTrend: period == 'week' ? -8 : null,
      confusions: [
        if (period == 'week')
          AnnotationDishesConfusionsInner(
            predicted: AnnotationDishRef(
              key: 'gombo',
              label: 'Gombo',
              thumbUrl: null,
            ),
            correct: AnnotationDishRef(
              key: 'eru',
              label: 'Eru',
              thumbUrl: null,
            ),
            count: 12,
          ),
      ],
    );
  }

  @override
  Future<AnnotationDishDetail> dish(
    String key, {
    required String period,
    required String tz,
  }) async {
    dishRequests.add((key, period, tz));
    return AnnotationDishDetail(
      key: key,
      label: 'Ndolé',
      thumbUrl: null,
      reviewsCount: 5,
      confirmedCount: 3,
      correctedCount: 2,
      agreementPercent: 60,
      state: AnnotationDishState.inProgress,
      isNew: false,
      daily: const [],
      photos: const [],
      breakdown: AnnotationDishDetailBreakdown(
        confirmed: 3,
        unusable: 0,
        skipped: 0,
        corrections: [
          AnnotationDishDetailBreakdownCorrectionsInner(
            key: 'eru',
            label: 'Eru',
            count: 2,
          ),
        ],
      ),
      rules: [
        AnnotationDishDetailRulesInner(
          correctKey: 'eru',
          correctLabel: 'Eru',
          support: 4,
          agreementPercent: 80,
        ),
      ],
    );
  }
}

AnnotationDishSummary summary(
  String key,
  String label, {
  int reviews = 6,
  bool isNew = false,
  AnnotationDishState state = AnnotationDishState.inProgress,
}) => AnnotationDishSummary(
  key: key,
  label: label,
  thumbUrl: null,
  reviewsCount: reviews,
  confirmedCount: reviews ~/ 2,
  correctedCount: reviews - reviews ~/ 2,
  agreementPercent: 50,
  state: state,
  isNew: isNew,
  daily: const [],
);

Annotator annotatorProfile({
  AnnotatorTier tier = AnnotatorTier.good,
  int? score = 91,
  bool validator = false,
  AnnotatorStatusEnum status = AnnotatorStatusEnum.active,
  AnnotatorReliabilityRetrain? retrain,
  AnnotatorSuspendedReasonEnum? suspendedReason,
  bool payoutReady = true,
}) => Annotator(
  payoutReady: payoutReady,
  country: 'CM',
  status: status,
  suspendedReason: suspendedReason,
  since: DateTime.utc(2026, 12),
  isValidator: validator,
  reliability: AnnotatorReliability(
    tier: tier,
    scorePercent: score,
    judgedCount: 42,
    calibrationMin: 30,
    retrain: retrain,
  ),
);

AnnotationDispute dispute(String id) => AnnotationDispute(
  analysisId: id,
  photoUrl: 'https://photos.test/$id.jpg',
  thumbUrl: 'https://photos.test/$id-t.jpg',
  predicted: AnnotationCardPredicted(
    key: 'ndole',
    label: 'Ndolé',
    confidencePercent: 40,
  ),
  alternatives: const [],
  items: const [],
  reviewsCount: 6,
  disputedAt: DateTime.utc(2026, 12, 28),
  votes: [
    AnnotationVote(
      dish: AnnotationVoteDish(key: 'eru', label: 'Eru'),
      unusable: false,
      count: 3,
      voters: [
        AnnotationVoteVotersInner(
          tier: AnnotatorTier.good,
          reliabilityPercent: 92,
        ),
        AnnotationVoteVotersInner(
          tier: AnnotatorTier.calibrating,
          reliabilityPercent: null,
        ),
      ],
    ),
    AnnotationVote(
      dish: null,
      unusable: true,
      count: 1,
      voters: [
        AnnotationVoteVotersInner(
          tier: AnnotatorTier.watch,
          reliabilityPercent: 74,
        ),
      ],
    ),
  ],
);

/// Session déjà ouverte sur le profil du dépôt (sans stockage de jetons).
class FakeSession extends SessionController {
  @override
  Future<SessionState> build() async =>
      ReadyState(await ref.read(annotRepositoryProvider).annotator());
}

AnnotatorStats annotatorStats() => AnnotatorStats(
  todayCount: 12,
  dailyGoal: 30,
  streakDays: 4,
  weekCount: 40,
  weekCorrect: 31,
  rulesThisWeek: 2,
  badges: [
    AnnotatorStatsBadgesInner(key: 'ndole', label: 'Ndolé', reviews: 25),
  ],
  weakDishes: [
    AnnotatorStatsWeakDishesInner(key: 'eru', label: 'Eru', mistakes: 3),
  ],
  leaderboard: AnnotatorStatsLeaderboard(
    rank: 2,
    total: 9,
    points: 28,
    top: [
      AnnotatorStatsLeaderboardTopInner(
        rank: 1,
        name: 'Paul E.',
        points: 35,
        me: false,
      ),
      AnnotatorStatsLeaderboardTopInner(
        rank: 2,
        name: 'Awa N.',
        points: 28,
        me: true,
      ),
    ],
  ),
  reliabilityHistory: [
    AnnotatorStatsReliabilityHistoryInner(
      day: DateTime(2026, 12, 27),
      scorePercent: 88,
      tier: AnnotatorTier.good,
    ),
    AnnotatorStatsReliabilityHistoryInner(
      day: DateTime(2026, 12, 28),
      scorePercent: 91,
      tier: AnnotatorTier.good,
    ),
  ],
);

/// Avis en attente gardés en mémoire (au lieu du fichier).
class MemoryOfflineStore implements OfflineReviewStore {
  MemoryOfflineStore([List<PendingReview>? initial]) : saved = initial ?? [];

  List<PendingReview> saved;

  @override
  Future<List<PendingReview>> load() async => List.of(saved);

  @override
  Future<void> save(List<PendingReview> reviews) async =>
      saved = List.of(reviews);
}

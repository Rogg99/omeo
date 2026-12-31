import 'package:omeo/features/marketing/data/marketing_repository.dart';
import 'package:omeo/features/marketing/domain/current_promo.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo_api/omeo_api.dart';

/// Rapprochement client simulé : une offre selon le motif, une carte de la
/// semaine fixe, un sondage dû jusqu'à la première réponse.
final class MarketingMockRepository implements MarketingRepository {
  const MarketingMockRepository(this._backend);

  final MockBackend _backend;

  static const _surveyKey = 'marketing.survey_answered';

  @override
  Future<CancelFlowResult> startCancelFlow(CancelReason reason) =>
      _backend.call(() {
        final (kind, offer) = switch (reason) {
          CancelReason.tooExpensive => (
            RetentionOfferKind.discount,
            RetentionOfferOffer(percent: 50, months: 3),
          ),
          CancelReason.notUsed => (
            RetentionOfferKind.freeDays,
            RetentionOfferOffer(days: 30),
          ),
          CancelReason.goalReached => (
            RetentionOfferKind.program,
            RetentionOfferOffer(),
          ),
          _ => (RetentionOfferKind.none, RetentionOfferOffer()),
        };
        return CancelFlowResult(
          id: '0194f7a0-0000-7000-8000-000000000301',
          reason: reason.value,
          offerKind: kind,
          offer: offer,
          status: kind == RetentionOfferKind.none
              ? CancelFlowResultStatusEnum.declined
              : CancelFlowResultStatusEnum.offered,
          expiresAt: DateTime.now().add(const Duration(days: 2)),
          canCancel: true,
          manageUrl: 'https://play.google.com/store/account/subscriptions',
        );
      });

  @override
  Future<RetentionOffer> answerOffer(String id, {required bool accept}) =>
      _backend.call(
        () => RetentionOffer(
          id: id,
          reason: 'too_expensive',
          offerKind: RetentionOfferKind.discount,
          offer: RetentionOfferOffer(percent: 50, months: 3),
          status: accept
              ? RetentionOfferStatusEnum.accepted
              : RetentionOfferStatusEnum.declined,
          expiresAt: null,
        ),
      );

  @override
  Future<WeeklyCard> weeklyCard() => _backend.call(
    () => WeeklyCard(
      weekStart: DateTime.now().subtract(const Duration(days: 7)),
      daysTracked: 5,
      meals: 14,
      bestDay: DateTime.now().subtract(const Duration(days: 3)),
      topDish: 'Ndolé',
      streak: 12,
      firstName: 'Awa',
    ),
  );

  @override
  Future<YearReview> yearReview() => _backend.call(
    () => YearReview(
      year: DateTime.now().year - 1,
      meals: 612,
      daysTracked: 241,
      bestStreak: 47,
      badges: 9,
      topDishes: const ['Ndolé', 'Poulet DG', 'Riz sauté'],
      firstName: 'Awa',
    ),
  );

  @override
  Future<RetentionOffer?> currentOffer() => _backend.call(
    () => RetentionOffer(
      id: '0194f7a0-0000-7000-8000-000000000302',
      reason: 'winback',
      offerKind: RetentionOfferKind.discount,
      offer: RetentionOfferOffer(percent: 40, months: 2),
      status: RetentionOfferStatusEnum.offered,
      expiresAt: DateTime.now().add(const Duration(days: 2)),
    ),
  );

  @override
  Future<CurrentPromo?> currentPromo() => _backend.call(
    () => CurrentPromo(
      code: 'FETE20',
      title: 'Nouvelle année, nouvelle série',
      message: "20 % sur Omeo Plus pour bien démarrer l'année.",
      discountKind: 'percent',
      discountValue: 20,
      label: '-20 %',
      planCodes: const [],
      endsOn: DateTime.now().add(const Duration(days: 3)),
      deeplink: 'omeo://plus',
    ),
  );

  @override
  Future<bool> surveyDue() =>
      _backend.call(() => _backend.state[_surveyKey] != true);

  @override
  Future<void> answerSurvey(int score, {String? comment}) =>
      _backend.call(() => _backend.state[_surveyKey] = true);

  @override
  Future<void> recordAttribution(AttributionInput input) =>
      _backend.call(() {});
}

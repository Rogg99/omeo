import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo/core/offline/read_cache.dart';
import 'package:omeo/features/marketing/domain/current_promo.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';

/// Rapprochement client : parcours « Avant de partir », offre de rétention,
/// carte de la semaine, sondage de satisfaction et origine de l'installation.
abstract interface class MarketingRepository {
  /// POST /me/subscription/cancel-flow : motif choisi, offre éventuelle.
  Future<CancelFlowResult> startCancelFlow(CancelReason reason);

  /// Acceptation ou refus d'une offre de rétention.
  Future<RetentionOffer> answerOffer(String id, {required bool accept});

  Future<WeeklyCard> weeklyCard();

  Future<YearReview> yearReview();

  /// Offre de rétention ou de reconquête en cours, s'il y en a une.
  Future<RetentionOffer?> currentOffer();

  /// Promotion d'un temps fort qui vise l'usager, s'il y en a une.
  Future<CurrentPromo?> currentPromo();

  /// Vrai quand l'API propose le sondage (au plus une fois par trimestre).
  Future<bool> surveyDue();

  Future<void> answerSurvey(int score, {String? comment});

  /// Origine de l'installation, envoyée une seule fois au premier lancement.
  Future<void> recordAttribution(AttributionInput input);
}

final class MarketingApiRepository implements MarketingRepository {
  const MarketingApiRepository(this._api);

  final OmeoApi _api;

  MarketingApi get _marketing => _api.getMarketingApi();

  @override
  Future<CancelFlowResult> startCancelFlow(CancelReason reason) => guardApi(
    () => _marketing.startCancelFlow(
      cancelFlowInput: CancelFlowInput(reason: reason),
    ),
  );

  @override
  Future<RetentionOffer> answerOffer(String id, {required bool accept}) =>
      guardApi(
        () => _marketing.answerRetentionOffer(
          id: id,
          answerRetentionOfferRequest: AnswerRetentionOfferRequest(
            accept: accept,
          ),
        ),
      );

  @override
  Future<WeeklyCard> weeklyCard() => guardApi(_marketing.getWeeklyCard);

  @override
  Future<YearReview> yearReview() => guardApi(_marketing.getYearReview);

  @override
  Future<RetentionOffer?> currentOffer() async =>
      (await guardApi(_marketing.getRetentionOffer)).offer;

  @override
  Future<CurrentPromo?> currentPromo() async {
    try {
      final response = await _api.dio.get<Map<String, dynamic>>(
        '/me/promo',
        options: Options(
          extra: {
            'secure': [
              {'type': 'http', 'scheme': 'bearer', 'name': 'bearer'},
            ],
          },
        ),
      );
      final promo = response.data?['promo'];
      return promo is Map<String, dynamic>
          ? CurrentPromo.fromJson(promo)
          : null;
    } on DioException catch (e) {
      throw failureFromDio(e);
    }
  }

  @override
  Future<bool> surveyDue() async => (await guardApi(_marketing.getSurvey)).due;

  @override
  Future<void> answerSurvey(int score, {String? comment}) => guardApi(
    () => _marketing.answerSurvey(
      surveyInput: SurveyInput(score: score, comment: comment),
    ),
  );

  @override
  Future<void> recordAttribution(AttributionInput input) => guardApi(
    () => _marketing.recordAttribution(attributionInput: input),
  );
}

/// Dépôt du rapprochement client. Le flavor mock le remplace.
final marketingRepositoryProvider = Provider<MarketingRepository>(
  (ref) => MarketingApiRepository(ref.watch(omeoApiProvider)),
);

/// Carte de la semaine (recalculée à chaque ouverture).
final FutureProvider<WeeklyCard> weeklyCardProvider =
    FutureProvider.autoDispose<WeeklyCard>(
      (ref) => ref.watch(marketingRepositoryProvider).weeklyCard(),
    );

/// Sondage dû ; une erreur vaut « pas de sondage ».
final FutureProvider<bool> surveyDueProvider = FutureProvider.autoDispose<bool>(
  (ref) async {
    try {
      return await ref.watch(marketingRepositoryProvider).surveyDue();
    } on ApiFailure {
      return false;
    }
  },
);

/// Bilan de l'année écoulée.
final FutureProvider<YearReview> yearReviewProvider =
    FutureProvider.autoDispose(
      (ref) => ref.watch(marketingRepositoryProvider).yearReview(),
    );

/// Promotion en cours pour l'usager ; une erreur vaut « aucune » (bannière
/// facultative, jamais un écran d'erreur).
final FutureProvider<CurrentPromo?> currentPromoProvider =
    FutureProvider.autoDispose<CurrentPromo?>((ref) async {
      try {
        return await ref.watch(marketingRepositoryProvider).currentPromo();
      } on ApiFailure {
        return null;
      }
    });

/// Offre en cours (ou aucune).
final FutureProvider<RetentionOffer?> currentOfferProvider =
    FutureProvider.autoDispose(
      (ref) => cachedLoad(
        ref,
        () => ref.watch(marketingRepositoryProvider).currentOffer(),
      ),
    );

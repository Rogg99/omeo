import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo_annot/app/providers.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';

/// Tout ce que l'app d'annotation demande à l'API (contrat, tag `annotation`).
abstract interface class AnnotRepository {
  Future<Tokens> login({required String email, required String password});
  Future<void> logout();

  /// Lève une [ProblemFailure] `not_annotator` pour un compte non annotateur.
  Future<Annotator> annotator();
  Future<Annotator> acceptInvitation(String code);
  Future<List<AnnotationCard>> queue({String? dish});
  Future<AnnotationCandidates> candidates(String predictedKey);

  /// Renvoie l'avis enregistré, avec le retour sur une photo de contrôle.
  Future<AnnotationReview> review(
    String analysisId,
    AnnotationReviewInput input,
  );

  /// Plats ayant reçu des avis sur la période (`day` ou `week`) ; [tz] est
  /// le fuseau IANA du téléphone.
  Future<AnnotationDishes> dishes({required String period, required String tz});
  Future<AnnotationDishDetail> dish(
    String key, {
    required String period,
    required String tz,
  });

  /// Analyses en désaccord du pays (validateurs, F8).
  Future<List<AnnotationDispute>> arbitration();
  Future<AnnotationDecision> decide(
    String analysisId,
    AnnotationDecisionInput input,
  );
}

final class AnnotApiRepository implements AnnotRepository {
  const AnnotApiRepository(this._api);

  final OmeoApi _api;

  AuthApi get _auth => _api.getAuthApi();
  AnnotationApi get _annotation => _api.getAnnotationApi();

  @override
  Future<Tokens> login({
    required String email,
    required String password,
  }) async {
    final result = await guardApi(
      () => _auth.login(
        loginRequest: LoginRequest(email: email, password: password),
      ),
    );
    return result.tokens;
  }

  @override
  Future<void> logout() => guardApi(
    () => _auth.logout(logoutRequest: LogoutRequest()),
  );

  @override
  Future<Annotator> annotator() => guardApi(_annotation.getAnnotator);

  @override
  Future<Annotator> acceptInvitation(String code) => guardApi(
    () => _annotation.acceptAnnotatorInvitation(
      acceptAnnotatorInvitationRequest: AcceptAnnotatorInvitationRequest(
        code: code,
      ),
    ),
  );

  @override
  Future<List<AnnotationCard>> queue({String? dish}) async {
    final page = await guardApi(
      () => _annotation.getAnnotationQueue(dish: dish),
    );
    return page.items;
  }

  @override
  Future<AnnotationCandidates> candidates(String predictedKey) => guardApi(
    () => _annotation.listAnnotationDishCandidates(key: predictedKey),
  );

  @override
  Future<AnnotationReview> review(
    String analysisId,
    AnnotationReviewInput input,
  ) => guardApi(
    () => _annotation.putAnnotationReview(
      id: analysisId,
      annotationReviewInput: input,
    ),
  );

  @override
  Future<AnnotationDishes> dishes({
    required String period,
    required String tz,
  }) =>
      guardApi(() => _annotation.listAnnotationDishes(period: period, tz: tz));

  @override
  Future<AnnotationDishDetail> dish(
    String key, {
    required String period,
    required String tz,
  }) => guardApi(
    () => _annotation.getAnnotationDish(key: key, period: period, tz: tz),
  );

  @override
  Future<List<AnnotationDispute>> arbitration() async {
    final list = await guardApi(_annotation.listAnnotationArbitration);
    return list.items;
  }

  @override
  Future<AnnotationDecision> decide(
    String analysisId,
    AnnotationDecisionInput input,
  ) => guardApi(
    () => _annotation.decideAnnotationArbitration(
      id: analysisId,
      annotationDecisionInput: input,
    ),
  );
}

final annotRepositoryProvider = Provider<AnnotRepository>(
  (ref) => AnnotApiRepository(ref.watch(apiProvider)),
);

import 'dart:typed_data';

import 'package:dio/dio.dart';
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

  /// Aliments fréquents du plat de la carte (F6).
  Future<List<AnnotationFoodsItemsInner>> foods(String analysisId);

  /// Objectif du jour, série, badges, classement (F11).
  Future<AnnotatorStats> stats({required String tz});

  /// Profil de paiement mobile money (F15) : un nouveau numéro reçoit un
  /// code SMS, à valider par [verifyPayout].
  Future<AnnotatorPayoutMethod> payoutMethod();
  Future<AnnotatorPayoutMethod> setPayoutMethod(
    AnnotatorPayoutMethodInput input,
  );
  Future<AnnotatorPayoutMethod> verifyPayout(String code);
  Future<AnnotatorPayoutMethod> resendPayoutCode();

  /// Gain de la semaine, cumul et relevés (F15).
  Future<AnnotatorPayroll> payroll();

  /// Avertissements reçus, du plus récent au plus ancien (F14).
  Future<AnnotatorWarnings> warnings();
  Future<void> markWarningsRead();

  /// Photo de terrain (F7) : téléversement JPEG puis plat de l'auteur.
  /// Lève une [ProblemFailure] `photo_consent_required` sans consentement.
  Future<AnnotationFieldPhoto> fieldPhoto({
    required Uint8List jpeg,
    required String dishKey,
    required String idempotencyKey,
    AnnotationPortion? portion,
  });

  /// Consentement à la conservation des photos (`photo_training`).
  Future<void> grantPhotoConsent();

  /// Analyses en désaccord du pays (validateurs, F8).
  Future<List<AnnotationDispute>> arbitration();
  Future<AnnotationDecision> decide(
    String analysisId,
    AnnotationDecisionInput input,
  );
}

final class AnnotApiRepository implements AnnotRepository {
  AnnotApiRepository(this._api, {Dio? storage}) : _storage = storage ?? Dio();

  final OmeoApi _api;

  /// Client nu pour le PUT présigné : aucun jeton ne part vers le stockage.
  final Dio _storage;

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
  Future<List<AnnotationFoodsItemsInner>> foods(String analysisId) async {
    final result = await guardApi(
      () => _annotation.listAnnotationFoods(id: analysisId),
    );
    return result.items;
  }

  @override
  Future<AnnotatorStats> stats({required String tz}) =>
      guardApi(() => _annotation.getAnnotatorStats(tz: tz));

  @override
  Future<AnnotatorPayoutMethod> payoutMethod() =>
      guardApi(_annotation.getAnnotatorPayoutMethod);

  @override
  Future<AnnotatorPayoutMethod> setPayoutMethod(
    AnnotatorPayoutMethodInput input,
  ) => guardApi(
    () => _annotation.setAnnotatorPayoutMethod(
      annotatorPayoutMethodInput: input,
    ),
  );

  @override
  Future<AnnotatorPayoutMethod> verifyPayout(String code) => guardApi(
    () => _annotation.verifyAnnotatorPayoutMethod(
      annotatorPayoutCode: AnnotatorPayoutCode(code: code),
    ),
  );

  @override
  Future<AnnotatorPayoutMethod> resendPayoutCode() =>
      guardApi(_annotation.resendAnnotatorPayoutCode);

  @override
  Future<AnnotatorPayroll> payroll() =>
      guardApi(_annotation.getAnnotatorPayroll);

  @override
  Future<AnnotatorWarnings> warnings() =>
      guardApi(_annotation.listAnnotatorWarnings);

  @override
  Future<void> markWarningsRead() =>
      guardApi(_annotation.markAnnotatorWarningsRead);

  @override
  Future<AnnotationFieldPhoto> fieldPhoto({
    required Uint8List jpeg,
    required String dishKey,
    required String idempotencyKey,
    AnnotationPortion? portion,
  }) async {
    final ticket = await guardApi(
      () => _api.getAccountApi().createUpload(
        idempotencyKey: idempotencyKey,
        createUploadRequest: CreateUploadRequest(
          kind: CreateUploadRequestKindEnum.mealPhoto,
          contentType: CreateUploadRequestContentTypeEnum.imageSlashJpeg,
          size: jpeg.length,
        ),
      ),
    );
    try {
      await _storage.request<void>(
        ticket.uploadUrl,
        data: Stream.fromIterable([jpeg]),
        options: Options(
          method: ticket.method.value,
          headers: {
            ...ticket.headers,
            Headers.contentLengthHeader: jpeg.length,
          },
        ),
      );
    } on DioException catch (e) {
      throw failureFromDio(e);
    }
    return guardApi(
      () => _annotation.createAnnotationFieldPhoto(
        annotationFieldPhotoInput: AnnotationFieldPhotoInput(
          uploadId: ticket.id,
          dishKey: dishKey,
          portion: portion,
        ),
      ),
    );
  }

  @override
  Future<void> grantPhotoConsent() => guardApi(
    () => _api.getAccountApi().updateConsents(
      updateConsentsRequest: UpdateConsentsRequest(
        consents: [
          ConsentInput(kind: ConsentKind.photoTraining, granted: true),
        ],
      ),
    ),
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

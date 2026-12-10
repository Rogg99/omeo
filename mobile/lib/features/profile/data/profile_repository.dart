import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_api/omeo_api.dart' as api show Image;

/// Compte Google ou Apple lié.
typedef SocialAccount = ListSocialAccounts200ResponseInner;

/// Profil, compte, appareils, consentements, export et suppression.
abstract interface class ProfileRepository {
  /// L'API recalcule les objectifs si nécessaire et renvoie l'utilisateur.
  Future<Me> updateProfile(ProfileUpdate update);

  /// Envoie la photo (JPEG déjà compressé) puis la définit comme avatar.
  Future<api.Image> setAvatar(
    Uint8List jpeg, {
    required String idempotencyKey,
  });

  /// [current] absent pour un compte social sans mot de passe. Révoque les
  /// autres sessions.
  Future<void> changePassword({required String next, String? current});

  Future<List<SocialAccount>> listSocialAccounts();

  /// Lie Google ou Apple au compte connecté (jeton vérifié par l'API).
  Future<SocialAccount> linkSocialAccount(LinkSocialAccountRequest request);

  /// Refusé (409 `last_login_method`) s'il ne reste aucun autre moyen de
  /// connexion.
  Future<void> unlinkSocialAccount(
    LinkSocialAccountRequestProviderEnum provider,
  );

  Future<List<Session>> listSessions();

  Future<void> revokeSession(String id);

  Future<ListConsents200Response> listConsents();

  Future<List<ConsentState>> updateConsents(List<ConsentInput> consents);

  Future<List<DataExport>> listExports();

  Future<DataExport> requestExport();

  /// Programme la suppression (purge à J+30) et révoque les sessions.
  Future<RequestAccountDeletion200Response> requestDeletion({
    String? password,
    String? reason,
  });
}

/// Implémentation sur l'API réelle.
final class ProfileApiRepository implements ProfileRepository {
  ProfileApiRepository(this._api, {Dio? storage}) : _storage = storage ?? Dio();

  final OmeoApi _api;

  /// Client nu pour le PUT présigné : aucun en-tête d'authentification ne
  /// doit partir vers le stockage.
  final Dio _storage;

  AccountApi get _account => _api.getAccountApi();

  @override
  Future<Me> updateProfile(ProfileUpdate update) =>
      guardApi(() => _account.updateProfile(profileUpdate: update));

  @override
  Future<api.Image> setAvatar(
    Uint8List jpeg, {
    required String idempotencyKey,
  }) async {
    final ticket = await guardApi(
      () => _account.createUpload(
        idempotencyKey: idempotencyKey,
        createUploadRequest: CreateUploadRequest(
          kind: CreateUploadRequestKindEnum.avatar,
          contentType: CreateUploadRequestContentTypeEnum.imageSlashJpeg,
          size: jpeg.length,
        ),
      ),
    );
    await putPresigned(_storage, ticket, jpeg);
    return guardApi(
      () => _account.setAvatar(
        setAvatarRequest: SetAvatarRequest(uploadId: ticket.id),
      ),
    );
  }

  @override
  Future<void> changePassword({required String next, String? current}) =>
      guardApi(
        () => _account.changePassword(
          changePasswordRequest: ChangePasswordRequest(
            currentPassword: current,
            newPassword: next,
          ),
        ),
      );

  @override
  Future<List<SocialAccount>> listSocialAccounts() =>
      guardApi(_account.listSocialAccounts);

  @override
  Future<SocialAccount> linkSocialAccount(LinkSocialAccountRequest request) =>
      guardApi(
        () => _account.linkSocialAccount(linkSocialAccountRequest: request),
      );

  @override
  Future<void> unlinkSocialAccount(
    LinkSocialAccountRequestProviderEnum provider,
  ) => guardApi(() => _account.unlinkSocialAccount(provider: provider.value));

  @override
  Future<List<Session>> listSessions() => guardApi(_account.listSessions);

  @override
  Future<void> revokeSession(String id) =>
      guardApi(() => _account.revokeSession(id: id));

  @override
  Future<ListConsents200Response> listConsents() =>
      guardApi(_account.listConsents);

  @override
  Future<List<ConsentState>> updateConsents(List<ConsentInput> consents) =>
      guardApi(
        () => _account.updateConsents(
          updateConsentsRequest: UpdateConsentsRequest(consents: consents),
        ),
      );

  @override
  Future<List<DataExport>> listExports() => guardApi(_account.listDataExports);

  @override
  Future<DataExport> requestExport() => guardApi(_account.requestDataExport);

  @override
  Future<RequestAccountDeletion200Response> requestDeletion({
    String? password,
    String? reason,
  }) => guardApi(
    () => _account.requestAccountDeletion(
      requestAccountDeletionRequest: RequestAccountDeletionRequest(
        confirm: RequestAccountDeletionRequestConfirmEnum.DELETE,
        password: password,
        reason: reason,
      ),
    ),
  );
}

/// PUT d'un fichier sur l'URL présignée d'un [UploadTicket].
Future<void> putPresigned(
  Dio storage,
  UploadTicket ticket,
  Uint8List bytes,
) async {
  try {
    await storage.request<void>(
      ticket.uploadUrl,
      data: Stream.fromIterable([bytes]),
      options: Options(
        method: ticket.method.value,
        headers: {
          ...ticket.headers,
          Headers.contentLengthHeader: bytes.length,
        },
      ),
    );
  } on DioException catch (e) {
    throw failureFromDio(e);
  }
}

final Provider<ProfileRepository> profileRepositoryProvider = Provider(
  (ref) => ProfileApiRepository(ref.watch(omeoApiProvider)),
);

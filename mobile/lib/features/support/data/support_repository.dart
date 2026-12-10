import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo/features/profile/data/profile_repository.dart';
import 'package:omeo_api/omeo_api.dart';

/// Rubrique de la FAQ et ses questions.
typedef FaqSection = ListFaq200ResponseInner;
typedef FaqItem = ListFaq200ResponseInnerItemsInner;

/// Aide : FAQ, demandes au support et pièces jointes.
abstract interface class SupportRepository {
  Future<List<FaqSection>> listFaq();

  Future<List<TicketSummary>> listTickets();

  /// Fil de la demande, sans les notes internes.
  Future<TicketDetail> getTicket(String id);

  /// Renvoie le numéro de la demande (« NY-10234 »).
  Future<String> createTicket(
    TicketInput input, {
    required String idempotencyKey,
  });

  /// Réponse de l'utilisateur dans le fil ; la demande repasse à traiter.
  /// Refusée (409 `ticket_closed`) si la demande est close.
  Future<TicketDetail> replyToTicket(
    String id,
    String body, {
    required String idempotencyKey,
  });

  /// Envoie une capture d'écran (JPEG compressé) ; renvoie son identifiant.
  Future<String> uploadAttachment(
    Uint8List jpeg, {
    required String idempotencyKey,
  });
}

/// Implémentation sur l'API réelle.
final class SupportApiRepository implements SupportRepository {
  SupportApiRepository(this._api, {Dio? storage}) : _storage = storage ?? Dio();

  final OmeoApi _api;

  /// Client nu pour le PUT présigné (aucun jeton vers le stockage).
  final Dio _storage;

  SupportApi get _support => _api.getSupportApi();

  @override
  Future<List<FaqSection>> listFaq() =>
      guardApi(() => _api.getContentApi().listFaq(audience: 'app'));

  @override
  Future<List<TicketSummary>> listTickets() => guardApi(_support.listMyTickets);

  @override
  Future<TicketDetail> getTicket(String id) =>
      guardApi(() => _support.getMyTicket(id: id));

  @override
  Future<TicketDetail> replyToTicket(
    String id,
    String body, {
    required String idempotencyKey,
  }) => guardApi(
    () => _support.replyMyTicket(
      id: id,
      idempotencyKey: idempotencyKey,
      replyMyTicketRequest: ReplyMyTicketRequest(body: body),
    ),
  );

  @override
  Future<String> createTicket(
    TicketInput input, {
    required String idempotencyKey,
  }) async {
    final created = await guardApi(
      () => _support.createTicket(
        idempotencyKey: idempotencyKey,
        ticketInput: input,
      ),
    );
    return created.number;
  }

  @override
  Future<String> uploadAttachment(
    Uint8List jpeg, {
    required String idempotencyKey,
  }) async {
    final ticket = await guardApi(
      () => _api.getAccountApi().createUpload(
        idempotencyKey: idempotencyKey,
        createUploadRequest: CreateUploadRequest(
          kind: CreateUploadRequestKindEnum.supportAttachment,
          contentType: CreateUploadRequestContentTypeEnum.imageSlashJpeg,
          size: jpeg.length,
        ),
      ),
    );
    await putPresigned(_storage, ticket, jpeg);
    return ticket.id;
  }
}

final Provider<SupportRepository> supportRepositoryProvider = Provider(
  (ref) => SupportApiRepository(ref.watch(omeoApiProvider)),
);

import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/features/support/data/support_repository.dart';
import 'package:omeo/mock/fixtures/support_fixtures.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo/mock/mock_backend_provider.dart';
import 'package:omeo_api/omeo_api.dart';

/// Aide et support simulés : les demandes envoyées s'ajoutent à la liste
/// pendant la session. Premier lancement : aucune demande.
final class SupportMockRepository implements SupportRepository {
  SupportMockRepository(this._backend);

  final MockBackend _backend;

  static const _ticketsKey = 'support.tickets';

  /// Fils des demandes, par identifiant.
  Map<String, TicketDetail> get _tickets =>
      (_backend.state[_ticketsKey] ??= <String, TicketDetail>{
            if (_backend.scenario != MockScenario.firstLaunch)
              syncTicketId: syncTicketDetail(DateTime.now()),
          })
          as Map<String, TicketDetail>;

  @override
  Future<List<FaqSection>> listFaq() => _backend.call(faqFixture);

  @override
  Future<List<TicketSummary>> listTickets() => _backend.call(
    () => [
      for (final t in _tickets.values)
        TicketSummary(
          id: t.id,
          number: t.number,
          subject: t.subject,
          category: t.category,
          status: t.status,
          hasUnreadReply: t.hasUnreadReply,
          updatedAt: t.updatedAt,
        ),
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
  );

  @override
  Future<TicketDetail> getTicket(String id) => _backend.call(() {
    final ticket = _tickets[id];
    if (ticket == null) {
      throw const ProblemFailure(status: 404, code: 'not_found');
    }
    return ticket;
  });

  @override
  Future<String> createTicket(
    TicketInput input, {
    required String idempotencyKey,
  }) => _backend.call(() {
    // Même clé : la demande déjà créée est renvoyée, sans doublon.
    final existing = _tickets[idempotencyKey];
    if (existing != null) return existing.number;
    final now = DateTime.now().toUtc();
    final number = 'NY-${10234 + _tickets.length}';
    _tickets[idempotencyKey] = TicketDetail.fromJson({
      'id': idempotencyKey,
      'number': number,
      'subject': input.subject,
      'category': input.category.value,
      'status': 'new',
      'has_unread_reply': false,
      'updated_at': now.toIso8601String(),
      'messages': [
        {
          'id': '$idempotencyKey-m',
          'direction': 'inbound',
          'author': null,
          'body': input.message,
          'created_at': now.toIso8601String(),
        },
      ],
    });
    return number;
  });

  @override
  Future<TicketDetail> replyToTicket(
    String id,
    String body, {
    required String idempotencyKey,
  }) => _backend.call(() {
    final ticket = _tickets[id];
    if (ticket == null) {
      throw const ProblemFailure(status: 404, code: 'not_found');
    }
    if (ticket.status == TicketStatus.closed) {
      throw const ProblemFailure(status: 409, code: ProblemCodes.ticketClosed);
    }
    // Même clé : la réponse déjà ajoutée n'est pas dupliquée.
    if (ticket.messages.any((m) => m.id == idempotencyKey)) return ticket;
    final now = DateTime.now().toUtc().toIso8601String();
    final json = ticket.toJson()
      ..['status'] = 'open'
      ..['updated_at'] = now
      ..['messages'] = [
        for (final m in ticket.messages) m.toJson(),
        {
          'id': idempotencyKey,
          'direction': 'inbound',
          'author': null,
          'body': body,
          'created_at': now,
        },
      ];
    return _tickets[id] = TicketDetail.fromJson(json);
  });

  @override
  Future<String> uploadAttachment(
    Uint8List jpeg, {
    required String idempotencyKey,
  }) => _backend.call(() => idempotencyKey);
}

/// Dépôt simulé du module support.
List<Override> supportMockOverrides() => [
  supportRepositoryProvider.overrideWith(
    (ref) => SupportMockRepository(ref.watch(mockBackendProvider)),
  ),
];

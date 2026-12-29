import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:omeo/core/offline/read_cache.dart';
import 'package:omeo/features/profile/data/photo_picker.dart';
import 'package:omeo/features/support/data/device_details.dart';
import 'package:omeo/features/support/data/support_repository.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:uuid/uuid.dart';

SupportRepository _repo(Ref ref) => ref.read(supportRepositoryProvider);

final FutureProvider<List<FaqSection>> faqProvider = FutureProvider.autoDispose(
  (ref) =>
      cachedLoad(ref, () => ref.watch(supportRepositoryProvider).listFaq()),
);

final FutureProvider<List<TicketSummary>> ticketsProvider =
    FutureProvider.autoDispose(
      (ref) => cachedLoad(
        ref,
        () => ref.watch(supportRepositoryProvider).listTickets(),
      ),
    );

final FutureProviderFamily<TicketDetail, String> ticketProvider = FutureProvider
    .autoDispose
    .family(
      (ref, id) => cachedLoad(
        ref,
        () => ref.watch(supportRepositoryProvider).getTicket(id),
      ),
    );

/// Recherche et rubrique choisies dans l'aide (SUP-01).
typedef FaqFilter = ({String query, String? category});

class FaqFilterController extends Notifier<FaqFilter> {
  @override
  FaqFilter build() => (query: '', category: null);

  // Le filtre est un état simple : un setter suffit.
  // ignore: avoid_setters_without_getters
  set query(String value) => state = (query: value, category: state.category);

  /// Choisit une rubrique, ou la retire si elle l'était déjà.
  void toggleCategory(String category) => state = (
    query: state.query,
    category: state.category == category ? null : category,
  );
}

final NotifierProvider<FaqFilterController, FaqFilter> faqFilterProvider =
    NotifierProvider(FaqFilterController.new);

/// Questions correspondant au filtre : rubrique, puis texte cherché dans la
/// question ou la réponse (sans tenir compte de la casse).
List<FaqItem> filterFaq(List<FaqSection> sections, FaqFilter filter) {
  final q = filter.query.trim().toLowerCase();
  return [
    for (final s in sections)
      if (filter.category == null || s.category == filter.category)
        for (final item in s.items)
          if (q.isEmpty ||
              item.question.toLowerCase().contains(q) ||
              item.answer.toLowerCase().contains(q))
            item,
  ];
}

/// Brouillon du formulaire de contact (SUP-02).
typedef TicketDraft = ({
  TicketCategory category,
  String subject,
  String message,
  Uint8List? screenshot,
});

/// Envoi d'une demande : capture éventuelle, informations techniques jointes
/// automatiquement, puis création. La clé d'idempotence est gardée jusqu'au
/// succès : un nouvel essai ne crée pas de doublon.
class TicketSender extends AsyncNotifier<void> {
  static const _uuid = Uuid();

  String _key = _uuid.v4();
  String _uploadKey = _uuid.v4();

  @override
  void build() {}

  /// Numéro de la demande créée, ou `null` en cas d'échec.
  Future<String?> send(TicketDraft draft) async {
    String? number;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = _repo(ref);
      final details = await ref.read(deviceDetailsProvider.future);
      final screenshot = draft.screenshot;
      final attachment = screenshot == null
          ? null
          : await repo.uploadAttachment(
              screenshot,
              idempotencyKey: _uploadKey,
            );
      number = await repo.createTicket(
        TicketInput(
          category: draft.category,
          subject: draft.subject.trim(),
          message: draft.message.trim(),
          attachmentIds: attachment == null ? null : [attachment],
          meta: TicketInputMeta(
            appVersion: details.appVersion,
            os: details.os,
            device: details.device,
          ),
        ),
        idempotencyKey: _key,
      );
      _key = _uuid.v4();
      _uploadKey = _uuid.v4();
      ref.invalidate(ticketsProvider);
    });
    return number;
  }

  /// Capture d'écran choisie dans la galerie (compressée sur l'appareil).
  Future<Uint8List?> pickScreenshot() =>
      ref.read(photoPickerProvider).pick(PhotoOrigin.gallery);
}

final AsyncNotifierProvider<TicketSender, void> ticketSenderProvider =
    AsyncNotifierProvider(TicketSender.new);

/// Réponse dans le fil d'une demande (SUP-04). La clé d'idempotence est
/// gardée jusqu'au succès : un nouvel essai ne double pas le message.
class TicketReplier extends AsyncNotifier<void> {
  static const _uuid = Uuid();

  String _key = _uuid.v4();

  @override
  void build() {}

  /// `true` si la réponse est partie ; le fil est alors rechargé.
  Future<bool> reply(String ticketId, String body) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repo(
        ref,
      ).replyToTicket(ticketId, body.trim(), idempotencyKey: _key);
      _key = _uuid.v4();
      ref
        ..invalidate(ticketProvider(ticketId))
        ..invalidate(ticketsProvider);
    });
    return !state.hasError;
  }
}

final AsyncNotifierProvider<TicketReplier, void> ticketReplierProvider =
    AsyncNotifierProvider(TicketReplier.new);

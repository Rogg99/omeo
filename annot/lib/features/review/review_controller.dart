import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:omeo_annot/features/review/offline_store.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';

/// Délai pendant lequel un avis peut être annulé avant son envoi (F4).
const undoWindow = Duration(seconds: 5);

/// Série de cartes en cours (au plus 20, choisies par le serveur).
@immutable
final class ReviewState {
  const ReviewState({
    this.cards = const [],
    this.index = 0,
    this.loading = true,
    this.failure,
    this.sent = 0,
    this.undoable = false,
    this.unsent = 0,
    this.feedback,
    this.feedbackSeq = 0,
  });

  final List<AnnotationCard> cards;
  final int index;
  final bool loading;

  /// Échec du chargement de la file.
  final ApiFailure? failure;

  /// Avis donnés pendant la série (envoyés ou en attente d'envoi).
  final int sent;

  /// Le dernier avis peut encore être annulé.
  final bool undoable;

  /// Avis qui n'ont pas pu partir (réseau) : renvoyés à la fin de la série.
  final int unsent;

  /// Dernier retour sur une photo de contrôle (F14) ; [feedbackSeq] change
  /// à chaque nouveau retour, même identique au précédent.
  final AnnotationReviewControl? feedback;
  final int feedbackSeq;

  AnnotationCard? get current => index < cards.length ? cards[index] : null;
  AnnotationCard? get next =>
      index + 1 < cards.length ? cards[index + 1] : null;

  /// Cartes après la courante : leurs photos sont préchargées (F12).
  List<AnnotationCard> get upcoming =>
      index + 1 < cards.length ? cards.sublist(index + 1) : const [];
  bool get finished => !loading && failure == null && current == null;

  ReviewState copyWith({
    List<AnnotationCard>? cards,
    int? index,
    bool? loading,
    ApiFailure? failure,
    bool clearFailure = false,
    int? sent,
    bool? undoable,
    int? unsent,
    AnnotationReviewControl? feedback,
    int? feedbackSeq,
  }) => ReviewState(
    cards: cards ?? this.cards,
    index: index ?? this.index,
    loading: loading ?? this.loading,
    failure: clearFailure ? null : failure ?? this.failure,
    sent: sent ?? this.sent,
    undoable: undoable ?? this.undoable,
    unsent: unsent ?? this.unsent,
    feedback: feedback ?? this.feedback,
    feedbackSeq: feedbackSeq ?? this.feedbackSeq,
  );
}

typedef _Pending = PendingReview;

/// Série de cartes, filtrée sur un plat quand [dish] est donné (F3).
class ReviewController extends Notifier<ReviewState> {
  ReviewController(this.dish);

  final String? dish;

  AnnotRepository get _repo => ref.read(annotRepositoryProvider);
  // Lu à la construction : il sert encore pendant la fermeture de la série.
  late OfflineReviewStore _store;

  _Pending? _pending;
  Timer? _timer;
  final List<_Pending> _failed = [];
  bool _restored = false;

  /// Garde sur le téléphone tout ce qui n'est pas encore parti.
  Future<void> _persist() => _store.save([..._failed, ?_pending]);

  @override
  ReviewState build() {
    _store = ref.read(offlineReviewStoreProvider);
    ref.onDispose(() {
      _timer?.cancel();
      // La série est quittée : l'avis en attente part tout de suite.
      unawaited(_sendPending());
    });
    unawaited(load());
    return const ReviewState();
  }

  Future<void> load() async {
    if (!_restored) {
      _restored = true;
      // Avis restés sur le téléphone (app fermée, réseau coupé) : renvoyés.
      _failed.addAll(await _store.load());
    }
    await flush();
    state = ReviewState(sent: state.sent, unsent: _failed.length);
    try {
      final cards = await _repo.queue(dish: dish);
      state = state.copyWith(cards: cards, index: 0, loading: false);
    } on ApiFailure catch (failure) {
      state = state.copyWith(loading: false, failure: failure);
    }
  }

  /// Enregistre l'avis sur la carte courante, passe à la suivante et envoie
  /// l'avis après [undoWindow] (sauf annulation).
  Future<void> submit(AnnotationReviewInput input) async {
    final card = state.current;
    if (card == null) return;
    await _sendPending();
    _pending = (analysisId: card.analysisId, input: input);
    _timer = Timer(undoWindow, () => unawaited(_sendPending()));
    unawaited(_persist());
    state = state.copyWith(
      index: state.index + 1,
      sent: state.sent + 1,
      undoable: true,
    );
  }

  /// Revient sur la carte du dernier avis, qui n'est pas envoyé.
  void undo() {
    if (_pending == null) return;
    _timer?.cancel();
    _pending = null;
    unawaited(_persist());
    state = state.copyWith(
      index: state.index - 1,
      sent: state.sent - 1,
      undoable: false,
    );
  }

  /// Envoie tout ce qui attend (fin de série, nouvelle série).
  Future<void> flush() async {
    _timer?.cancel();
    await _sendPending();
    final retry = List.of(_failed);
    _failed.clear();
    for (final review in retry) {
      await _send(review);
    }
    await _persist();
    if (ref.mounted) state = state.copyWith(unsent: _failed.length);
  }

  Future<void> _sendPending() async {
    final pending = _pending;
    if (pending == null) return;
    _pending = null;
    if (ref.mounted) state = state.copyWith(undoable: false);
    await _send(pending);
    await _persist();
    if (ref.mounted) state = state.copyWith(unsent: _failed.length);
  }

  Future<void> _send(_Pending review) async {
    try {
      final saved = await _repo.review(review.analysisId, review.input);
      if (saved.control case final control? when ref.mounted) {
        state = state.copyWith(
          feedback: control,
          feedbackSeq: state.feedbackSeq + 1,
        );
      }
    } on ProblemFailure catch (e) {
      // 404 : l'analyse a été tranchée entre-temps, l'avis n'a plus d'objet.
      // Les autres refus (validation) ne réussiraient pas mieux plus tard.
      if (e.status == 429) _failed.add(review);
    } on ApiFailure {
      _failed.add(review); // réseau : on réessaiera
    }
  }
}

final NotifierProviderFamily<ReviewController, ReviewState, String?>
reviewProvider = NotifierProvider.autoDispose
    .family<ReviewController, ReviewState, String?>(ReviewController.new);

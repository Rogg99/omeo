import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo_annot/app/providers.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';
import 'package:omeo_client/global_errors.dart';

/// Où en est la personne : déconnectée, connectée sans invitation,
/// ou annotatrice.
sealed class SessionState {
  const SessionState();
}

final class SignedOutState extends SessionState {
  const SignedOutState();
}

final class NeedsInvitationState extends SessionState {
  const NeedsInvitationState();
}

final class ReadyState extends SessionState {
  const ReadyState(this.annotator);
  final Annotator annotator;
}

/// Code d'erreur de l'API pour un compte qui n'est pas annotateur.
const notAnnotatorCode = 'not_annotator';

class SessionController extends AsyncNotifier<SessionState> {
  AnnotRepository get _repo => ref.read(annotRepositoryProvider);

  @override
  Future<SessionState> build() async {
    final events = ref
        .watch(globalErrorsProvider)
        .events
        .where((e) => e is SignedOut)
        .listen((_) => state = const AsyncData(SignedOutState()));
    ref.onDispose(events.cancel);

    if (await ref.read(tokenStoreProvider).read() == null) {
      return const SignedOutState();
    }
    return _resolve();
  }

  Future<SessionState> _resolve() async {
    try {
      return ReadyState(await _repo.annotator());
    } on ProblemFailure catch (e) {
      if (e.code == notAnnotatorCode) return const NeedsInvitationState();
      if (e.code == ProblemCodes.notAuthenticated) {
        return const SignedOutState();
      }
      rethrow;
    }
  }

  /// Lève une [ApiFailure] : l'écran affiche le message selon son code.
  Future<void> login({required String email, required String password}) async {
    final tokens = await _repo.login(email: email, password: password);
    await ref.read(tokenStoreProvider).write((
      access: tokens.access,
      refresh: tokens.refresh,
    ));
    state = AsyncData(await _resolve());
  }

  Future<void> acceptInvitation(String code) async {
    state = AsyncData(ReadyState(await _repo.acceptInvitation(code)));
  }

  Future<void> logout() async {
    try {
      await _repo.logout();
    } on ApiFailure {
      // La session est fermée localement quoi qu'il arrive.
    }
    await ref.read(tokenStoreProvider).clear();
    state = const AsyncData(SignedOutState());
  }

  /// Relit le profil (palier, score) sans écran de chargement ; un échec
  /// garde l'état connu.
  Future<void> refresh() async {
    if (state.value is! ReadyState) return;
    try {
      state = AsyncData(await _resolve());
    } on ApiFailure {
      // Hors ligne : le profil affiché reste celui de la dernière lecture.
    }
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_resolve);
  }
}

final sessionProvider = AsyncNotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

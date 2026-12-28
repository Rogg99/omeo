import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/features/home/home_shell.dart';
import 'package:omeo_annot/features/home/me_screen.dart';
import 'package:omeo_annot/features/home/tasks_screen.dart';
import 'package:omeo_annot/features/review/review_screen.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/features/session/session_screens.dart';

abstract final class Paths {
  static const splash = '/';
  static const login = '/login';
  static const invite = '/invite';
  static const tasks = '/tasks';
  static const me = '/me';
  static const review = '/review';
}

final routerProvider = Provider<GoRouter>((ref) {
  // Le routeur suit la session sans être recréé.
  final session = ValueNotifier<AsyncValue<SessionState>>(
    ref.read(sessionProvider),
  );
  ref
    ..listen(sessionProvider, (_, next) => session.value = next)
    ..onDispose(session.dispose);

  final router = GoRouter(
    initialLocation: Paths.splash,
    refreshListenable: session,
    redirect: (context, state) {
      final value = session.value;
      final here = state.matchedLocation;
      final target = switch (value) {
        AsyncData(value: SignedOutState()) => Paths.login,
        AsyncData(value: NeedsInvitationState()) => Paths.invite,
        AsyncData(value: ReadyState()) => null,
        _ => Paths.splash,
      };
      if (target != null) return here == target ? null : target;
      // Annotateur prêt : l'accueil et la connexion mènent aux tâches.
      const entry = {Paths.splash, Paths.login, Paths.invite};
      return entry.contains(here) ? Paths.tasks : null;
    },
    routes: [
      GoRoute(path: Paths.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Paths.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Paths.invite, builder: (_, _) => const InviteScreen()),
      GoRoute(path: Paths.review, builder: (_, _) => const ReviewScreen()),
      ShellRoute(
        builder: (_, state, child) =>
            HomeShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(path: Paths.tasks, builder: (_, _) => const TasksScreen()),
          GoRoute(path: Paths.me, builder: (_, _) => const MeScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

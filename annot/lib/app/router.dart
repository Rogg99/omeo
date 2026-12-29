import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/features/arbitration/arbitration_screen.dart';
import 'package:omeo_annot/features/dishes/dish_screen.dart';
import 'package:omeo_annot/features/dishes/dishes_providers.dart';
import 'package:omeo_annot/features/dishes/dishes_screen.dart';
import 'package:omeo_annot/features/field/field_photo_screen.dart';
import 'package:omeo_annot/features/home/home_shell.dart';
import 'package:omeo_annot/features/home/me_screen.dart';
import 'package:omeo_annot/features/payroll/payout_screen.dart';
import 'package:omeo_annot/features/review/review_screen.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/features/session/session_screens.dart';
import 'package:omeo_annot/features/session/suspended_screen.dart';
import 'package:omeo_api/omeo_api.dart' show AnnotatorStatusEnum;

abstract final class Paths {
  static const splash = '/';
  static const login = '/login';
  static const invite = '/invite';
  static const today = '/today';
  static const week = '/week';
  static const me = '/me';
  static const review = '/review';
  static const suspended = '/suspended';

  /// Profil de paiement (F15) : obligatoire avant la première série.
  static const payout = '/payout';

  /// Photo de terrain de l'annotateur (F7).
  static const fieldPhoto = '/field-photo';

  /// Analyses à trancher (validateurs seulement, F8).
  static const arbitration = '/arbitration';

  /// Série filtrée sur un plat (bouton « Annoter ce plat », F3).
  static String reviewOf(String dish) =>
      Uri(path: review, queryParameters: {'dish': dish}).toString();

  /// Détail d'un plat (F3) sur la période de l'onglet d'origine.
  static String dish(String key, DishPeriod period) => Uri(
    path: '/dishes/${Uri.encodeComponent(key)}',
    queryParameters: {'period': period.value},
  ).toString();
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
        AsyncData(value: ReadyState(:final annotator))
            when annotator.status == AnnotatorStatusEnum.suspended =>
          Paths.suspended,
        AsyncData(value: ReadyState(:final annotator))
            when !annotator.payoutReady =>
          Paths.payout,
        AsyncData(value: ReadyState()) => null,
        _ => Paths.splash,
      };
      if (target != null) return here == target ? null : target;
      // Annotateur prêt : l'accueil et la connexion mènent aux tâches.
      const entry = {
        Paths.splash,
        Paths.login,
        Paths.invite,
        Paths.suspended,
      };
      return entry.contains(here) ? Paths.today : null;
    },
    routes: [
      GoRoute(path: Paths.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Paths.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Paths.invite, builder: (_, _) => const InviteScreen()),
      GoRoute(
        path: Paths.fieldPhoto,
        builder: (_, _) => const FieldPhotoScreen(),
      ),
      GoRoute(path: Paths.payout, builder: (_, _) => const PayoutScreen()),
      GoRoute(
        path: Paths.suspended,
        builder: (_, _) => const SuspendedScreen(),
      ),
      GoRoute(
        path: Paths.review,
        builder: (_, state) =>
            ReviewScreen(dish: state.uri.queryParameters['dish']),
      ),
      GoRoute(
        path: '/dishes/:key',
        builder: (_, state) => DishScreen(
          dishKey: state.pathParameters['key']!,
          period: DishPeriod.parse(state.uri.queryParameters['period']),
        ),
      ),
      ShellRoute(
        builder: (_, state, child) =>
            HomeShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: Paths.today,
            builder: (_, _) => const DishesScreen(period: DishPeriod.day),
          ),
          GoRoute(
            path: Paths.week,
            builder: (_, _) => const DishesScreen(period: DishPeriod.week),
          ),
          GoRoute(
            path: Paths.arbitration,
            builder: (_, _) => const ArbitrationScreen(),
          ),
          GoRoute(path: Paths.me, builder: (_, _) => const MeScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

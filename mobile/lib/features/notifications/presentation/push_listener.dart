import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/auth/application/session.dart';
import 'package:omeo/features/notifications/application/notifications_controllers.dart';
import 'package:omeo/features/notifications/application/push_notifications.dart';
import 'package:omeo/features/notifications/notifications_routes.dart';

/// Branche les notifications push sur la session et la navigation :
/// enregistrement du jeton une fois connecté, ouverture du lien d'une push
/// touchée, bandeau pour une push reçue app ouverte.
class PushListener extends ConsumerStatefulWidget {
  const PushListener({required this.router, required this.child, super.key});

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends ConsumerState<PushListener> {
  final _subscriptions = <StreamSubscription<Object?>>[];

  @override
  void initState() {
    super.initState();
    if (!ref.read(pushAvailableProvider)) return;
    final push = ref.read(pushControllerProvider);
    _subscriptions
      ..add(push.opened().listen(_open))
      ..add(push.foreground().listen(_foreground));
    // Session déjà ouverte au lancement, puis chaque nouvelle connexion.
    if (ref.read(sessionProvider) == SessionStatus.signedIn) {
      unawaited(push.register());
    }
    ref.listenManual(sessionProvider, (previous, next) {
      if (next == SessionStatus.signedIn && previous != next) {
        unawaited(push.register());
      }
    });
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    super.dispose();
  }

  /// Push touchée : ouvre la page du lien interne (jamais une page externe),
  /// seulement si la session est ouverte.
  void _open(PushMessage message) {
    unawaited(ref.read(pushControllerProvider).markOpened(message));
    final link = message.deeplink;
    final path = link == null ? null : notificationPath(link);
    if (path == null || ref.read(sessionProvider) != SessionStatus.signedIn) {
      return;
    }
    unawaited(widget.router.push(path));
  }

  void _foreground(({String? title, PushMessage message}) event) {
    ref
      ..invalidate(notificationsProvider)
      ..invalidate(unreadNotificationsProvider);
    final context = widget.router.routerDelegate.navigatorKey.currentContext;
    final title = event.title;
    if (context == null || !context.mounted || title == null) return;
    final link = event.message.deeplink;
    showOmeoToast(
      context,
      title,
      icon: OmeoIcons.bell,
      actionLabel: link == null
          ? null
          : AppLocalizations.of(context).commonActionView,
      onAction: () => _open(event.message),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/app/navigation/feature_routes.dart';
import 'package:omeo/features/notifications/notifications_paths.dart';
import 'package:omeo/features/notifications/presentation/notification_settings_screen.dart';
import 'package:omeo/features/notifications/presentation/notifications_screen.dart';

/// Chemin interne d'un lien profond de notification (`omeo://journal` ou
/// `/journal`). Tout autre lien est ignoré : une notification n'ouvre jamais
/// de page externe.
String? notificationPath(String link) {
  final uri = Uri.tryParse(link.trim());
  if (uri == null) return null;
  if (uri.scheme == 'omeo') {
    final path = '/${uri.host}${uri.path}';
    return uri.hasQuery ? '$path?${uri.query}' : path;
  }
  if (!uri.hasScheme && uri.path.startsWith('/') && !link.startsWith('//')) {
    return uri.toString();
  }
  return null;
}

/// Routes du module notifications : centre et réglages.
FeatureRoutes notificationsRoutes(Ref ref) => FeatureRoutes(
  routes: [
    GoRoute(
      path: NotificationsPaths.center,
      builder: (context, state) => NotificationsScreen(
        onOpenSettings: () => context.push(NotificationsPaths.settings),
        onOpen: (link) {
          final path = notificationPath(link);
          if (path != null) unawaited(context.push(path));
        },
      ),
    ),
    GoRoute(
      path: NotificationsPaths.settings,
      builder: (context, state) => const NotificationSettingsScreen(),
    ),
  ],
);

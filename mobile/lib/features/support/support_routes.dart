import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/app/bootstrap.dart';
import 'package:omeo/app/navigation/feature_routes.dart';
import 'package:omeo/core/platform/external_links.dart';
import 'package:omeo/features/support/presentation/help_screens.dart';
import 'package:omeo/features/support/presentation/system_screens.dart';
import 'package:omeo/features/support/support_paths.dart';
import 'package:omeo_api/omeo_api.dart' show TicketCategory;

/// Routes du module support : écrans bloquants (426, compte suspendu),
/// aide, contact et fil des demandes.
FeatureRoutes supportRoutes(Ref ref) {
  final config = ref.watch(appConfigProvider);
  return FeatureRoutes(
    routes: [
      GoRoute(
        path: SupportPaths.upgrade,
        builder: (context, state) => UpgradeRequiredScreen(
          onUpdate: () async => openExternal(await storeUri(config)),
        ),
      ),
      GoRoute(
        path: SupportPaths.suspended,
        builder: (context, state) => AccountSuspendedScreen(
          onContact: () => unawaited(
            openExternal(supportUri(state.uri.queryParameters['support'])),
          ),
        ),
      ),
      GoRoute(
        path: SupportPaths.help,
        builder: (context, state) => HelpScreen(
          onWrite: () => context.push(SupportPaths.contact),
          onOpenTicket: (id) => context.push(SupportPaths.ticketOf(id)),
        ),
      ),
      GoRoute(
        path: SupportPaths.contact,
        builder: (context, state) {
          final category = state.uri.queryParameters['category'];
          return ContactScreen(
            initialCategory:
                TicketCategory.values
                    .where((c) => c.value == category)
                    .firstOrNull ??
                TicketCategory.question,
            onSent: (number) => context.pushReplacement(
              Uri(
                path: SupportPaths.sent,
                queryParameters: {'number': number},
              ).toString(),
            ),
          );
        },
      ),
      GoRoute(
        path: SupportPaths.sent,
        builder: (context, state) => TicketSentScreen(
          number: state.uri.queryParameters['number'],
          onDone: context.pop,
        ),
      ),
      GoRoute(
        path: SupportPaths.ticket,
        builder: (context, state) =>
            TicketScreen(id: state.pathParameters['id']!),
      ),
    ],
  );
}

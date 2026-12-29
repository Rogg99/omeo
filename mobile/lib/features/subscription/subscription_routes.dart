import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/app/navigation/feature_routes.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo/core/config/app_config.dart';
import 'package:omeo/core/platform/external_links.dart';
import 'package:omeo/features/marketing/presentation/before_leaving_screen.dart';
import 'package:omeo/features/marketing/presentation/offer_screen.dart';
import 'package:omeo/features/subscription/data/subscription_repository.dart';
import 'package:omeo/features/subscription/presentation/payments_screen.dart';
import 'package:omeo/features/subscription/presentation/paywall_screen.dart';
import 'package:omeo/features/subscription/presentation/referral_screen.dart';
import 'package:omeo/features/subscription/presentation/subscription_screen.dart';
import 'package:omeo/features/subscription/subscription_paths.dart';
import 'package:omeo_client/api_failure.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Page des abonnements du store de l'appareil.
Uri _storeSubscriptionsUri() => defaultTargetPlatform == TargetPlatform.iOS
    ? Uri.parse('https://apps.apple.com/account/subscriptions')
    : Uri.parse('https://play.google.com/store/account/subscriptions');

/// Partage sur WhatsApp en priorité ; sans WhatsApp, feuille du système.
Future<void> _shareOnWhatsApp(String message) async {
  final uri = Uri.parse(
    'https://wa.me/?text=${Uri.encodeComponent(message)}',
  );
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened) await _shareElsewhere(message);
}

Future<void> _shareElsewhere(String message) =>
    SharePlus.instance.share(ShareParams(text: message));

/// Routes du module abonnement et parrainage.
FeatureRoutes subscriptionRoutes(Ref ref) {
  // Abonnement pris sur le site : portail de paiement ouvert dans le
  // navigateur.
  Future<void> manageOnWeb() async {
    try {
      final url = await ref
          .read(subscriptionRepositoryProvider)
          .billingPortalUrl(returnUrl: '${AppConfig.websiteUrl}/compte');
      await openExternal(Uri.parse(url));
    } on ApiFailure catch (e) {
      ref.read(globalErrorBusProvider).report(e);
    }
  }

  return FeatureRoutes(
    routes: [
      GoRoute(
        path: SubscriptionPaths.plus,
        builder: (context, state) =>
            PaywallScreen(onClose: context.pop, onSubscribed: context.pop),
      ),
      GoRoute(
        path: SubscriptionPaths.subscription,
        builder: (context, state) => SubscriptionScreen(
          navigation: (
            onBack: context.pop,
            onPayments: () =>
                unawaited(context.push(SubscriptionPaths.payments)),
            onDiscoverPlus: () =>
                unawaited(context.push(SubscriptionPaths.plus)),
            onReferral: () =>
                unawaited(context.push(SubscriptionPaths.referral)),
            // « Avant de partir » d'abord : motif, offre éventuelle, puis
            // la gestion du store ou du site.
            onManageStore: () => unawaited(
              context.push('${SubscriptionPaths.leave}?channel=store'),
            ),
            onManageWeb: () => unawaited(
              context.push('${SubscriptionPaths.leave}?channel=web'),
            ),
          ),
        ),
        routes: [
          GoRoute(
            path: 'offer',
            builder: (context, state) => OfferScreen(onBack: context.pop),
          ),
          GoRoute(
            path: 'leave',
            builder: (context, state) {
              final web = state.uri.queryParameters['channel'] == 'web';
              return BeforeLeavingScreen(
                navigation: (
                  onBack: context.pop,
                  onProceed: () {
                    context.pop();
                    unawaited(
                      web
                          ? manageOnWeb()
                          : openExternal(_storeSubscriptionsUri()),
                    );
                  },
                ),
              );
            },
          ),
          GoRoute(
            path: 'payments',
            builder: (context, state) => PaymentsScreen(
              onBack: context.pop,
              onReceipt: (uri) => unawaited(openExternal(uri)),
            ),
          ),
        ],
      ),
      GoRoute(
        path: SubscriptionPaths.referral,
        builder: (context, state) => ReferralScreen(
          navigation: (
            onBack: context.pop,
            shareOnWhatsApp: (m) => unawaited(_shareOnWhatsApp(m)),
            shareElsewhere: (m) => unawaited(_shareElsewhere(m)),
          ),
        ),
      ),
    ],
  );
}

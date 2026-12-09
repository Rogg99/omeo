import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/app/bootstrap.dart';
import 'package:omeo/app/navigation/feature_routes.dart';
import 'package:omeo/core/platform/external_links.dart';
import 'package:omeo/features/auth/auth_paths.dart';
import 'package:omeo/features/gamification/gamification_paths.dart';
import 'package:omeo/features/notifications/notifications_paths.dart';
import 'package:omeo/features/profile/presentation/account_screen.dart';
import 'package:omeo/features/profile/presentation/body_goal_screen.dart';
import 'package:omeo/features/profile/presentation/delete_account_screen.dart';
import 'package:omeo/features/profile/presentation/privacy_screen.dart';
import 'package:omeo/features/profile/presentation/profile_screen.dart';
import 'package:omeo/features/profile/presentation/settings_screens.dart';
import 'package:omeo/features/profile/profile_paths.dart';
import 'package:omeo/features/subscription/subscription_paths.dart';
import 'package:omeo/features/support/support_paths.dart';

/// Page de gestion des abonnements du store de l'appareil.
Uri _storeSubscriptions() => storeKey() == 'app_store'
    ? Uri.parse('https://apps.apple.com/account/subscriptions')
    : Uri.parse('https://play.google.com/store/account/subscriptions');

String _child(String path, String parent) => path.substring(parent.length + 1);

/// Routes du module profil : onglet Profil et ses paramètres.
FeatureRoutes profileRoutes(Ref ref) {
  final config = ref.watch(appConfigProvider);
  return FeatureRoutes(
    tabs: {
      AppTab.profile: [
        GoRoute(
          path: ProfilePaths.profile,
          builder: (context, state) => ProfileScreen(
            navigation: (
              openSettings: () => context.push(ProfilePaths.settings),
              editBody: () => context.push(ProfilePaths.body),
              openAccount: () => context.push(ProfilePaths.account),
              openHealth: () => context.push(ProfilePaths.health),
              openHelp: () => context.push(SupportPaths.help),
              openSubscription: () =>
                  context.push(SubscriptionPaths.subscription),
              discoverPlus: () => context.push(SubscriptionPaths.plus),
              openReferral: () => context.push(SubscriptionPaths.referral),
              openRewards: () => context.push(GamificationPaths.rewards),
            ),
          ),
          routes: [
            GoRoute(
              path: _child(ProfilePaths.account, ProfilePaths.profile),
              builder: (context, state) => const AccountScreen(),
            ),
            GoRoute(
              path: _child(ProfilePaths.health, ProfilePaths.profile),
              builder: (context, state) => const HealthSettingsScreen(),
            ),
            GoRoute(
              path: _child(ProfilePaths.settings, ProfilePaths.profile),
              builder: (context, state) => SettingsScreen(
                navigation: (
                  openLanguage: () => context.push(ProfilePaths.language),
                  openUnits: () => context.push(ProfilePaths.units),
                  openNotifications: () =>
                      context.push(NotificationsPaths.settings),
                  openPrivacy: () => context.push(ProfilePaths.privacy),
                  openHelp: () => context.push(SupportPaths.help),
                  openDeleteAccount: () =>
                      context.push(ProfilePaths.deleteAccount),
                  rateInStore: () async => openExternal(await storeUri(config)),
                  contactSupport: () => context.push(SupportPaths.contact),
                ),
              ),
              routes: [
                GoRoute(
                  path: _child(ProfilePaths.language, ProfilePaths.settings),
                  builder: (context, state) => const LanguageScreen(),
                ),
                GoRoute(
                  path: _child(ProfilePaths.units, ProfilePaths.settings),
                  builder: (context, state) => const UnitsScreen(),
                ),
                GoRoute(
                  path: _child(ProfilePaths.privacy, ProfilePaths.settings),
                  builder: (context, state) => PrivacyScreen(
                    openDocument: (kind) =>
                        context.push(AuthPaths.legalOf(kind)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    },
    routes: [
      GoRoute(
        path: ProfilePaths.body,
        builder: (context, state) => const BodyGoalScreen(),
      ),
      GoRoute(
        path: ProfilePaths.deleteAccount,
        builder: (context, state) => DeleteAccountScreen(
          onManageStoreSubscription: () =>
              unawaited(openExternal(_storeSubscriptions())),
        ),
      ),
    ],
  );
}

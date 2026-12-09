import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/app/navigation/feature_routes.dart';
import 'package:omeo/features/gamification/gamification_paths.dart';
import 'package:omeo/features/gamification/presentation/challenge_screen.dart';
import 'package:omeo/features/gamification/presentation/challenges_screen.dart';
import 'package:omeo/features/gamification/presentation/level_up_screen.dart';
import 'package:omeo/features/gamification/presentation/participation_screen.dart';
import 'package:omeo/features/gamification/presentation/points_history_screen.dart';
import 'package:omeo/features/gamification/presentation/rewards_screen.dart';
import 'package:omeo/features/subscription/subscription_paths.dart';
import 'package:omeo/features/tracking/tracking_paths.dart';
import 'package:omeo_api/omeo_api.dart';

/// Routes du module challenges et récompenses.
FeatureRoutes gamificationRoutes(Ref ref) => FeatureRoutes(
  routes: [
    GoRoute(
      path: GamificationPaths.challenges,
      builder: (context, state) => ChallengesScreen(
        navigation: (
          onBack: context.pop,
          onParticipation: (p) => unawaited(
            context.push(GamificationPaths.participationOf(p.id)),
          ),
          onChallenge: (c) =>
              unawaited(context.push(GamificationPaths.challengeOf(c.id))),
        ),
      ),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) => ChallengeScreen(
            challengeId: state.pathParameters['id']!,
            navigation: (
              onBack: context.pop,
              onJoined: (p) => context.pushReplacement(
                GamificationPaths.participationOf(p.id),
              ),
              onPlus: () => unawaited(context.push(SubscriptionPaths.plus)),
            ),
          ),
        ),
      ],
    ),
    GoRoute(
      path: GamificationPaths.participation,
      builder: (context, state) => ParticipationScreen(
        participationId: state.pathParameters['id']!,
        navigation: (
          onBack: context.pop,
          onLeft: context.pop,
          onAll: () => context.pushReplacement(GamificationPaths.challenges),
          onLevelUp: (level) => unawaited(
            context.push(GamificationPaths.levelUp, extra: level),
          ),
        ),
      ),
    ),
    GoRoute(
      path: GamificationPaths.rewards,
      builder: (context, state) => RewardsScreen(
        navigation: (
          onBack: context.pop,
          onHistory: () => unawaited(context.push(GamificationPaths.history)),
          onChallenges: () =>
              unawaited(context.push(GamificationPaths.challenges)),
        ),
      ),
      routes: [
        GoRoute(
          path: 'history',
          builder: (context, state) => PointsHistoryScreen(onBack: context.pop),
        ),
        GoRoute(
          path: 'level-up',
          redirect: (context, state) =>
              state.extra is LevelInfo ? null : TrackingPaths.home,
          builder: (context, state) => LevelUpScreen(
            level: state.extra! as LevelInfo,
            onDone: context.pop,
          ),
        ),
      ],
    ),
  ],
);

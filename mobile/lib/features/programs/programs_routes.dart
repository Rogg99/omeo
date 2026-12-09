import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/app/navigation/feature_routes.dart';
import 'package:omeo/features/content/content_paths.dart';
import 'package:omeo/features/gamification/gamification_paths.dart';
import 'package:omeo/features/programs/presentation/program_day_screen.dart';
import 'package:omeo/features/programs/presentation/program_screen.dart';
import 'package:omeo/features/programs/presentation/program_week_screen.dart';
import 'package:omeo/features/programs/presentation/programs_screen.dart';
import 'package:omeo/features/programs/programs_paths.dart';
import 'package:omeo/features/subscription/subscription_paths.dart';
import 'package:omeo/features/training/training_paths.dart';

/// Routes du module des programmes.
FeatureRoutes programsRoutes(Ref ref) => FeatureRoutes(
  routes: [
    GoRoute(
      path: ProgramsPaths.catalog,
      builder: (context, state) => ProgramsScreen(
        navigation: (
          onBack: context.pop,
          onProgram: (p) =>
              unawaited(context.push(ProgramsPaths.programOf(p.id))),
          onActive: () => unawaited(context.push(ProgramsPaths.day)),
        ),
      ),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) => ProgramScreen(
            programId: state.pathParameters['id']!,
            navigation: (
              onBack: context.pop,
              onStarted: () => context.pushReplacement(ProgramsPaths.day),
              onLocked: () => unawaited(context.push(SubscriptionPaths.plus)),
            ),
          ),
        ),
      ],
    ),
    GoRoute(
      path: ProgramsPaths.day,
      builder: (context, state) => ProgramDayScreen(
        initialDate: DateTime.tryParse(state.uri.queryParameters['date'] ?? ''),
        navigation: (
          onBack: context.pop,
          onWeek: () => unawaited(context.push(ProgramsPaths.week)),
          onRecipe: (id) => unawaited(context.push(ContentPaths.recipeOf(id))),
          onWorkout: (id) =>
              unawaited(context.push(TrainingPaths.workoutOf(id))),
          onPrograms: () => context.pushReplacement(ProgramsPaths.catalog),
          onLevelUp: (level) => unawaited(
            context.push(GamificationPaths.levelUp, extra: level),
          ),
        ),
      ),
    ),
    GoRoute(
      path: ProgramsPaths.week,
      builder: (context, state) => ProgramWeekScreen(
        navigation: (
          onBack: context.pop,
          onDay: (date) => context.pushReplacement(ProgramsPaths.dayOf(date)),
          onQuit: () => context.go(ProgramsPaths.catalog),
        ),
      ),
    ),
  ],
);

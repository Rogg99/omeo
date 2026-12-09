import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/app/navigation/feature_routes.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/content/content_paths.dart';
import 'package:omeo/features/content/presentation/plant_screen.dart';
import 'package:omeo/features/content/presentation/plants_screen.dart';
import 'package:omeo/features/content/presentation/prevention_screen.dart';
import 'package:omeo/features/content/presentation/recipe_screen.dart';
import 'package:omeo/features/content/presentation/recipes_screen.dart';
import 'package:omeo/features/meals/meals_paths.dart';
import 'package:omeo/features/subscription/subscription_paths.dart';
import 'package:omeo/features/tracking/tracking_paths.dart';

/// Recette mise en attente du réseau : retour à l'accueil avec un message.
void _queued(BuildContext context) {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  context.go(TrackingPaths.home);
  messenger.showSnackBar(SnackBar(content: Text(l.appMealOfflineQueued)));
}

/// Routes du module des contenus : recettes, plantes, prévention.
FeatureRoutes contentRoutes(Ref ref) => FeatureRoutes(
  routes: [
    GoRoute(
      path: ContentPaths.recipes,
      builder: (context, state) => RecipesScreen(
        onBack: context.pop,
        onRecipe: (r) => unawaited(context.push(ContentPaths.recipeOf(r.id))),
      ),
    ),
    GoRoute(
      path: ContentPaths.recipe,
      builder: (context, state) => RecipeScreen(
        recipeId: state.pathParameters['id']!,
        navigation: (
          onBack: context.pop,
          onPlus: () => unawaited(context.push(SubscriptionPaths.plus)),
          onSaved: (result) => context.pushReplacement(
            MealsPaths.saved,
            extra: (result: result, corrections: 0),
          ),
          onQueued: () => _queued(context),
          onPlant: (id) => unawaited(context.push(ContentPaths.plantOf(id))),
        ),
      ),
    ),
    GoRoute(
      path: ContentPaths.plants,
      builder: (context, state) => PlantsScreen(
        navigation: (
          onBack: context.pop,
          onPlant: (p) => unawaited(context.push(ContentPaths.plantOf(p.id))),
          onPrevention: () => unawaited(context.push(ContentPaths.prevention)),
        ),
      ),
    ),
    GoRoute(
      path: ContentPaths.plant,
      builder: (context, state) => PlantScreen(
        plantId: state.pathParameters['id']!,
        onBack: context.pop,
        onRecipe: (id) => unawaited(context.push(ContentPaths.recipeOf(id))),
      ),
    ),
    GoRoute(
      path: ContentPaths.prevention,
      builder: (context, state) => PreventionScreen(
        navigation: (
          onBack: context.pop,
          onRecipe: (id) => unawaited(context.push(ContentPaths.recipeOf(id))),
          onPlant: (id) => unawaited(context.push(ContentPaths.plantOf(id))),
          onScan: () => unawaited(context.push(MealsPaths.camera)),
          onPlus: () => unawaited(context.push(SubscriptionPaths.plus)),
        ),
      ),
    ),
  ],
);

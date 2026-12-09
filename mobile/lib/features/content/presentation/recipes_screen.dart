import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/content/application/content_controller.dart';
import 'package:omeo/features/content/presentation/remote_image.dart';
import 'package:omeo_api/omeo_api.dart' show RecipeSummary;

/// Durée maximale du filtre rapide « < 30 min ».
const _quickMinutes = 30;

/// Recettes (REC-01) : recherche, filtre rapide, favoris.
class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({
    required this.onBack,
    required this.onRecipe,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<RecipeSummary> onRecipe;

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String? _query;
  bool _quick = false;
  bool _favorites = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final q = value.trim();
      setState(() => _query = q.isEmpty ? null : q);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final filter = (
      query: _query,
      maxMinutes: _quick ? _quickMinutes : null,
      favorites: _favorites,
    );
    final recipes = ref.watch(recipesProvider(filter));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: _favorites ? l.appContentFavorites : l.appContentRecipes,
              backLabel: l.commonActionBack,
              onBack: widget.onBack,
              trailing: Semantics(
                selected: _favorites,
                child: OmeoIconButton(
                  icon: OmeoIcons.heart,
                  semanticLabel: l.appContentFavorites,
                  onPressed: () => setState(() => _favorites = !_favorites),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: OmeoTextField(
                controller: _search,
                hint: l.appContentSearchRecipes,
                icon: OmeoIcons.search,
                textInputAction: TextInputAction.search,
                onChanged: _onQuery,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Row(
                children: [
                  OmeoChip(
                    label: l.appContentFilterAll,
                    selected: !_quick,
                    onTap: () => setState(() => _quick = false),
                  ),
                  const SizedBox(width: 8),
                  OmeoChip(
                    label: l.appContentFilterQuick,
                    selected: _quick,
                    onTap: () => setState(() => _quick = true),
                  ),
                ],
              ),
            ),
            Expanded(
              child: switch (recipes) {
                AsyncValue(value: final list?) when list.isEmpty => EmptyState(
                  icon: OmeoIcons.search,
                  title: l.appContentRecipesEmpty,
                ),
                AsyncValue(value: final list?) => GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) => RecipeCard(
                    recipe: list[i],
                    onTap: () => widget.onRecipe(list[i]),
                  ),
                ),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appContentRecipesError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(recipesProvider(filter)),
                ),
                _ => GridView.count(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.82,
                  children: [
                    for (var i = 0; i < 4; i++)
                      const Skeleton(height: 180, radius: OmeoTokens.rLg),
                  ],
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte d'une recette : photo, nom, durée et apports renvoyés par l'API.
class RecipeCard extends StatelessWidget {
  const RecipeCard({required this.recipe, required this.onTap, super.key});

  final RecipeSummary recipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final kcal = recipe.kcalPerServing;
    return OmeoCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: recipe.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(OmeoTokens.rLg),
                  ),
                  child: RemoteImage(recipe.image),
                ),
                if (recipe.locked)
                  const PositionedDirectional(
                    top: 8,
                    end: 8,
                    child: BadgeIcon(
                      OmeoIcons.lock,
                      tone: OmeoTone.contrast,
                      size: BadgeSize.small,
                      round: true,
                    ),
                  )
                else if (recipe.isFavorite ?? false)
                  const PositionedDirectional(
                    top: 8,
                    end: 8,
                    child: BadgeIcon(
                      OmeoIcons.heart,
                      tone: OmeoTone.accent,
                      size: BadgeSize.small,
                      round: true,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.name,
                  style: text.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  kcal == null
                      ? l.appContentMinutes(recipe.totalMinutes)
                      : l.appContentRecipeMeta(recipe.totalMinutes, kcal),
                  style: text.labelSmall?.copyWith(color: t.text3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/formatters.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/content/application/content_controller.dart';
import 'package:omeo/features/content/presentation/remote_image.dart';
import 'package:omeo/features/meals/application/dish_controller.dart';
import 'package:omeo/features/meals/application/meal_writer.dart';
import 'package:omeo/features/meals/presentation/dish_screen.dart'
    show NutrientStats;
import 'package:omeo/features/meals/presentation/meal_type_chips.dart';
import 'package:omeo_api/omeo_api.dart'
    show MealType, MealWriteResult, RecipeDetail;

/// Destinations de la fiche recette, fournies par le routeur.
typedef RecipeNavigation = ({
  VoidCallback onBack,

  /// Recette réservée à Plus (REC-03).
  VoidCallback onPlus,

  /// Recette ajoutée au journal : écran « repas enregistré ».
  ValueChanged<MealWriteResult> onSaved,

  /// Recette mise en file d'attente sans réseau.
  VoidCallback onQueued,
  ValueChanged<String> onPlant,
});

/// Fiche recette (REC-02) : apports par portion, ingrédients à cocher,
/// étapes et ajout au journal (REC-04). En Free, une recette Plus montre un
/// aperçu flouté (REC-03).
class RecipeScreen extends ConsumerStatefulWidget {
  const RecipeScreen({
    required this.recipeId,
    required this.navigation,
    super.key,
  });

  final String recipeId;
  final RecipeNavigation navigation;

  @override
  ConsumerState<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends ConsumerState<RecipeScreen> {
  final _checked = <int>{};
  bool? _favorite;
  bool _saving = false;

  Future<void> _toggleFavorite(RecipeDetail recipe) async {
    final next = !(_favorite ?? recipe.isFavorite ?? false);
    setState(() => _favorite = next);
    unawaited(HapticFeedback.selectionClick());
    try {
      await ref
          .read(contentActionsProvider)
          .setRecipeFavorite(recipe.id, favorite: next);
    } on ApiFailure {
      if (mounted) setState(() => _favorite = !next);
    }
  }

  Future<void> _add(RecipeDetail recipe) async {
    final choice = await showOmeoSheet<(DishPortion, MealType)>(
      context: context,
      title: AppLocalizations.of(context).appContentAddTitle,
      closeLabel: AppLocalizations.of(context).commonActionClose,
      builder: (context) => AddRecipeSheet(recipe: recipe),
    );
    if (choice == null || !mounted) return;
    setState(() => _saving = true);
    try {
      final outcome = await ref
          .read(contentActionsProvider)
          .addToJournal(
            recipeId: recipe.id,
            portion: choice.$1,
            mealType: choice.$2,
          );
      unawaited(HapticFeedback.mediumImpact());
      switch (outcome) {
        case MealSaved(:final result):
          widget.navigation.onSaved(result);
        case MealQueued():
          widget.navigation.onQueued();
      }
    } on ApiFailure {
      // Déjà présenté par le bus global d'erreurs.
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final recipe = ref.watch(recipeProvider(widget.recipeId));
    final value = recipe.value;
    return Scaffold(
      body: switch (recipe) {
        AsyncValue(value: final r?) => _Content(
          recipe: r,
          favorite: _favorite ?? r.isFavorite ?? false,
          checked: _checked,
          onBack: widget.navigation.onBack,
          onFavorite: () => unawaited(_toggleFavorite(r)),
          onCheck: (i) => setState(
            () => _checked.contains(i) ? _checked.remove(i) : _checked.add(i),
          ),
          onPlus: widget.navigation.onPlus,
          onPlant: widget.navigation.onPlant,
        ),
        AsyncValue(:final error?) => SafeArea(
          child: Column(
            children: [
              OmeoTopBar(
                title: '',
                backLabel: l.commonActionBack,
                onBack: widget.navigation.onBack,
              ),
              Expanded(
                child: EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appContentRecipeError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () =>
                      ref.invalidate(recipeProvider(widget.recipeId)),
                ),
              ),
            ],
          ),
        ),
        _ => const Center(child: OmeoSpinner()),
      },
      bottomNavigationBar: value == null || value.locked
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: OmeoButton(
                label: l.appContentAddToMeal,
                icon: OmeoIcons.plus,
                loading: _saving,
                onPressed: _saving ? null : () => unawaited(_add(value)),
              ),
            ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.recipe,
    required this.favorite,
    required this.checked,
    required this.onBack,
    required this.onFavorite,
    required this.onCheck,
    required this.onPlus,
    required this.onPlant,
  });

  final RecipeDetail recipe;
  final bool favorite;
  final Set<int> checked;
  final VoidCallback onBack;
  final VoidCallback onFavorite;
  final ValueChanged<int> onCheck;
  final VoidCallback onPlus;
  final ValueChanged<String> onPlant;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final tags = recipe.tagLabels ?? const [];
    final plants = recipe.relatedPlants ?? const [];
    final steps = [...recipe.steps]..sort((a, b) => a.order.compareTo(b.order));

    Widget info(OmeoIcons icon, String label) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: t.surface2,
          borderRadius: BorderRadius.circular(OmeoTokens.rMd),
        ),
        child: Column(
          children: [
            OmeoIcon(icon, color: t.text2),
            const SizedBox(height: 4),
            Text(label, style: text.titleSmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );

    final ingredients = OmeoList(
      children: [
        for (final (i, ing) in recipe.ingredients.indexed)
          Semantics(
            checked: checked.contains(i),
            child: OmeoListTile(
              leading: SelectionMark(selected: checked.contains(i)),
              title: ing.label,
              trailing: ing.grams == null
                  ? null
                  : Text(
                      l.appContentGrams(ing.grams!),
                      style: text.bodySmall?.copyWith(color: t.text3),
                    ),
              showChevron: false,
              onTap: recipe.locked ? null : () => onCheck(i),
            ),
          ),
      ],
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              RemoteImage(recipe.image, height: 300, width: double.infinity),
              PositionedDirectional(
                top: MediaQuery.paddingOf(context).top + 12,
                start: 16,
                end: 16,
                child: Row(
                  children: [
                    OmeoIconButton(
                      icon: OmeoIcons.chevL,
                      semanticLabel: l.commonActionBack,
                      mirrorInRtl: true,
                      onPressed: onBack,
                    ),
                    const Spacer(),
                    if (!recipe.locked)
                      Semantics(
                        selected: favorite,
                        child: OmeoIconButton(
                          icon: OmeoIcons.heart,
                          semanticLabel: favorite
                              ? l.appContentFavoriteRemove
                              : l.appContentFavoriteAdd,
                          onPressed: onFavorite,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          sliver: SliverList.list(
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (recipe.locked)
                    OmeoTag(
                      l.appContentPlusTag,
                      tone: OmeoTone.contrast,
                      icon: OmeoIcons.lock,
                    ),
                  for (final tag in tags) OmeoTag(tag),
                ],
              ),
              const SizedBox(height: OmeoTokens.space2),
              Semantics(
                header: true,
                child: Text(recipe.name, style: text.headlineMedium),
              ),
              if (recipe.country != null)
                Text(
                  recipe.country!,
                  style: text.bodySmall?.copyWith(color: t.text2),
                ),
              const SizedBox(height: OmeoTokens.space4),
              Row(
                children: [
                  info(
                    OmeoIcons.clock,
                    l.appContentMinutes(recipe.totalMinutes),
                  ),
                  if (recipe.difficulty != null) ...[
                    const SizedBox(width: 8),
                    info(
                      OmeoIcons.sliders,
                      l.appContentDifficulty(recipe.difficulty!.value),
                    ),
                  ],
                  const SizedBox(width: 8),
                  info(OmeoIcons.users, l.appContentServings(recipe.servings)),
                ],
              ),
              const SizedBox(height: OmeoTokens.space3),
              Text(
                l.appContentPerServing,
                style: text.labelSmall?.copyWith(color: t.text3),
              ),
              const SizedBox(height: OmeoTokens.space2),
              NutrientStats(
                nutrients: recipe.nutrientsPerServing,
                caption: l.appContentPerServingCaption,
              ),
              const SizedBox(height: OmeoTokens.space6),
              SectionTitle(l.appContentIngredients),
              const SizedBox(height: OmeoTokens.space3),
              if (recipe.locked)
                _LockedPreview(onPlus: onPlus, child: ingredients)
              else ...[
                ingredients,
                const SizedBox(height: OmeoTokens.space6),
                SectionTitle(l.appContentSteps),
                const SizedBox(height: OmeoTokens.space3),
                for (final s in steps) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: t.contrast,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          context.number(s.order),
                          style: text.labelMedium?.copyWith(
                            color: t.onContrast,
                          ),
                        ),
                      ),
                      const SizedBox(width: OmeoTokens.space3),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(s.text, style: text.bodyMedium),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                if (plants.isNotEmpty) ...[
                  const SizedBox(height: OmeoTokens.space4),
                  SectionTitle(l.appContentPlants),
                  const SizedBox(height: OmeoTokens.space3),
                  OmeoList(
                    children: [
                      for (final p in plants)
                        OmeoListTile(
                          icon: OmeoIcons.leaf,
                          title: p.commonName,
                          subtitle: p.scientificName,
                          onTap: () => onPlant(p.id),
                        ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// REC-03 : contenu flouté et valeur de Plus.
class _LockedPreview extends StatelessWidget {
  const _LockedPreview({required this.onPlus, required this.child});

  final VoidCallback onPlus;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(
          child: Opacity(
            opacity: 0.6,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: child,
            ),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 290),
          child: OmeoCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.appContentLockedTitle,
                  style: text.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  l.appContentLockedBody,
                  style: text.bodySmall?.copyWith(color: context.omeo.text2),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: OmeoTokens.space3),
                OmeoButton(
                  label: l.appContentLockedCta,
                  size: OmeoButtonSize.small,
                  expand: false,
                  onPressed: onPlus,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// REC-04 : choix de la portion et du repas, en un geste.
class AddRecipeSheet extends ConsumerStatefulWidget {
  const AddRecipeSheet({required this.recipe, super.key});

  final RecipeDetail recipe;

  @override
  ConsumerState<AddRecipeSheet> createState() => _AddRecipeSheetState();
}

class _AddRecipeSheetState extends ConsumerState<AddRecipeSheet> {
  DishPortion _portion = DishPortion.one;
  MealType? _mealType;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final mealType = _mealType ?? ref.watch(suggestedMealTypeProvider).value;
    final kcal = widget.recipe.kcalPerServing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(OmeoTokens.rMd),
              child: RemoteImage(widget.recipe.image, width: 56, height: 56),
            ),
            const SizedBox(width: OmeoTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.recipe.name, style: text.titleSmall),
                  if (kcal != null)
                    Text(
                      l.appContentKcalPerServing(kcal),
                      style: text.bodySmall?.copyWith(color: t.text2),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: OmeoTokens.space5),
        Eyebrow(l.appContentPortion),
        const SizedBox(height: OmeoTokens.space2),
        OmeoSegmented<DishPortion>(
          segments: [
            for (final p in DishPortion.values)
              (value: p, label: l.appMealDishPortionValue(p.key)),
          ],
          selected: _portion,
          onChanged: (p) => setState(() => _portion = p),
        ),
        const SizedBox(height: OmeoTokens.space5),
        Eyebrow(l.appContentMeal),
        const SizedBox(height: OmeoTokens.space2),
        MealTypeChips(
          selected: mealType,
          onChanged: (type) => setState(() => _mealType = type),
        ),
        const SizedBox(height: OmeoTokens.space6),
        OmeoButton(
          label: mealType == null
              ? l.commonStateLoading
              : l.appMealDishAddTo(mealType.value),
          onPressed: mealType == null
              ? null
              : () => Navigator.of(context).pop((_portion, mealType)),
        ),
      ],
    );
  }
}

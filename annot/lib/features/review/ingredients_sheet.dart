import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/buttons.dart';
import 'package:omeo_ui/widgets/feedback.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';

/// Un ingrédient de l'assiette, masse en grammes.
typedef Ingredient = ({String foodId, String label, int grams});

/// Ingrédients et portion corrigés par manipulation (F6).
typedef IngredientsChoice = ({
  List<Ingredient> items,
  AnnotationPortion portion,
});

/// Masse maximale du curseur, et repères visuels plutôt que des grammes.
const maxGrams = 600;
const _landmarks = [(15, 'spoon'), (150, 'ladle'), (350, 'plate')];

final FutureProviderFamily<List<AnnotationFoodsItemsInner>, String>
_foodsProvider = FutureProvider.autoDispose
    .family<List<AnnotationFoodsItemsInner>, String>(
      (ref, analysisId) => ref.watch(annotRepositoryProvider).foods(analysisId),
    );

String portionLabel(AppLocalizations l10n, AnnotationPortion portion) =>
    switch (portion) {
      AnnotationPortion.small => l10n.annotIngredientsPortionSmall,
      AnnotationPortion.normal => l10n.annotIngredientsPortionNormal,
      AnnotationPortion.large => l10n.annotIngredientsPortionLarge,
    };

/// Ouvre la feuille ; null si l'annotateur la ferme sans valider.
Future<IngredientsChoice?> showIngredientsSheet(
  BuildContext context, {
  required AnnotationCard card,
  IngredientsChoice? initial,
}) => showOmeoSheet<IngredientsChoice>(
  context: context,
  title: AppLocalizations.of(context).annotIngredientsTitle,
  builder: (_) => _IngredientsBody(
    card: card,
    initial:
        initial ??
        (
          items: [
            for (final item in card.items)
              (
                foodId: item.foodId,
                label: item.label,
                grams: item.grams.clamp(0, maxGrams),
              ),
          ],
          portion: AnnotationPortion.normal,
        ),
  ),
);

class _IngredientsBody extends ConsumerStatefulWidget {
  const _IngredientsBody({required this.card, required this.initial});

  final AnnotationCard card;
  final IngredientsChoice initial;

  @override
  ConsumerState<_IngredientsBody> createState() => _IngredientsBodyState();
}

class _IngredientsBodyState extends ConsumerState<_IngredientsBody> {
  late final List<Ingredient> _items = List.of(widget.initial.items);
  late AnnotationPortion _portion = widget.initial.portion;

  void _setGrams(int index, double grams) => setState(() {
    final item = _items[index];
    _items[index] = (
      foodId: item.foodId,
      label: item.label,
      grams: grams.round(),
    );
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final chosen = {for (final item in _items) item.foodId};
    final foods = ref.watch(_foodsProvider(widget.card.analysisId));

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _items.isEmpty
              ? l10n.annotIngredientsNone
              : l10n.annotIngredientsDetected,
          style: text.bodySmall?.copyWith(color: t.text2),
        ),
        const SizedBox(height: 8),
        for (final (index, item) in _items.indexed) ...[
          Row(
            children: [
              Expanded(
                child: Text(item.label, style: text.titleSmall),
              ),
              Text(l10n.annotIngredientsGrams('${item.grams}')),
              IconButton(
                tooltip: l10n.annotIngredientsRemove(item.label),
                icon: const OmeoIcon(OmeoIcons.x, size: 18),
                onPressed: () => setState(() => _items.removeAt(index)),
              ),
            ],
          ),
          Slider(
            value: item.grams.toDouble().clamp(0, maxGrams.toDouble()),
            max: maxGrams.toDouble(),
            divisions: maxGrams ~/ 5,
            label: l10n.annotIngredientsGrams('${item.grams}'),
            onChanged: (value) => _setGrams(index, value),
          ),
          _Landmarks(onPick: (grams) => _setGrams(index, grams.toDouble())),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        Text(l10n.annotIngredientsAdd, style: text.titleSmall),
        const SizedBox(height: 8),
        switch (foods) {
          AsyncData(:final value) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final food in value)
                if (!chosen.contains(food.foodId))
                  ActionChip(
                    avatar: const OmeoIcon(OmeoIcons.plus, size: 16),
                    label: Text(food.label),
                    onPressed: () => setState(
                      () => _items.add((
                        foodId: food.foodId,
                        label: food.label,
                        grams: food.grams.clamp(0, maxGrams),
                      )),
                    ),
                  ),
            ],
          ),
          AsyncError() => const SizedBox.shrink(),
          _ => const LinearProgressIndicator(),
        },
        const SizedBox(height: 16),
        Text(l10n.annotIngredientsPortion, style: text.titleSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final (portion, size) in const [
              (AnnotationPortion.small, 22.0),
              (AnnotationPortion.normal, 30.0),
              (AnnotationPortion.large, 38.0),
            ])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    selected: _portion == portion,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _portion = portion),
                    label: SizedBox(
                      height: 64,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OmeoIcon(OmeoIcons.utensils, size: size),
                          const SizedBox(height: 4),
                          Text(portionLabel(l10n, portion)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        OmeoButton(
          label: l10n.annotIngredientsDone,
          onPressed: () => Navigator.of(
            context,
          ).pop<IngredientsChoice>((items: _items, portion: _portion)),
        ),
      ],
    );
  }
}

/// Repères visuels du curseur : cuillère, louche, assiette.
class _Landmarks extends StatelessWidget {
  const _Landmarks({required this.onPick});

  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String name(String key) => switch (key) {
      'spoon' => l10n.annotIngredientsSpoon,
      'ladle' => l10n.annotIngredientsLadle,
      _ => l10n.annotIngredientsPlate,
    };
    return Wrap(
      spacing: 8,
      children: [
        for (final (grams, key) in _landmarks)
          TextButton(
            onPressed: () => onPick(grams),
            child: Text(
              '${name(key)} · ${l10n.annotIngredientsGrams('$grams')}',
            ),
          ),
      ],
    );
  }
}

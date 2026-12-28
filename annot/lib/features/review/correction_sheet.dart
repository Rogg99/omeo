import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:omeo_annot/app/failures.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/buttons.dart';
import 'package:omeo_ui/widgets/feedback.dart';

/// Plat choisi en correction.
typedef DishChoice = ({String key, String label});

/// Plats du pays, proches du plat prédit d'abord (une requête par plat).
final FutureProviderFamily<AnnotationCandidates, String> _candidatesProvider =
    FutureProvider.autoDispose.family<AnnotationCandidates, String>(
      (ref, key) => ref.read(annotRepositoryProvider).candidates(key),
    );

/// Grille « C'est plutôt… » : idées de l'IA, puis plats par famille.
Future<DishChoice?> showCorrectionSheet(
  BuildContext context,
  AnnotationCard card,
) => showOmeoSheet<DishChoice>(
  context: context,
  title: AppLocalizations.of(context).annotCorrectionTitle,
  builder: (_) => _CorrectionGrid(card: card),
);

class _CorrectionGrid extends ConsumerStatefulWidget {
  const _CorrectionGrid({required this.card});

  final AnnotationCard card;

  @override
  ConsumerState<_CorrectionGrid> createState() => _CorrectionGridState();
}

class _CorrectionGridState extends ConsumerState<_CorrectionGrid> {
  DishChoice? _picked;
  AnnotationDishFamily? _family;

  void _pick(DishChoice dish) => setState(() => _picked = dish);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final predictedKey = widget.card.predicted.key;
    final alternatives = [
      for (final alt in widget.card.alternatives)
        if (alt.key != predictedKey) alt,
    ];
    final candidates = ref.watch(_candidatesProvider(predictedKey));

    Widget heading(String label) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: text.labelMedium?.copyWith(color: t.text2),
      ),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .75,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                if (alternatives.isNotEmpty) ...[
                  heading(l10n.annotCorrectionAi),
                  _Grid(
                    columns: 2,
                    children: [
                      for (final alt in alternatives)
                        _Tile(
                          label: alt.label,
                          detail: alt.probabilityPercent == null
                              ? null
                              : '${alt.probabilityPercent} %',
                          selected: _picked?.key == alt.key,
                          onTap: () => _pick((key: alt.key, label: alt.label)),
                        ),
                    ],
                  ),
                ],
                heading(l10n.annotCorrectionFamilies),
                switch (candidates) {
                  AsyncData(:final value) => _families(context, value),
                  AsyncError(:final error) => Text(
                    failureMessage(l10n, error),
                  ),
                  _ => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                },
              ],
            ),
          ),
          const SizedBox(height: 16),
          OmeoButton(
            label: _picked == null
                ? l10n.annotCorrectionPick
                : l10n.annotCorrectionSubmit(_picked!.label),
            onPressed: _picked == null
                ? null
                : () => Navigator.of(context).pop(_picked),
          ),
        ],
      ),
    );
  }

  Widget _families(BuildContext context, AnnotationCandidates value) {
    final l10n = AppLocalizations.of(context);
    final items = [
      for (final item in value.items)
        if (item.key != widget.card.predicted.key) item,
    ];
    if (items.isEmpty) return Text(l10n.annotCorrectionEmpty);
    final family = _family ?? value.families.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in value.families)
              ChoiceChip(
                label: Text(familyLabel(l10n, f)),
                selected: f == family,
                onSelected: (_) => setState(() => _family = f),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _Grid(
          columns: 3,
          children: [
            for (final item in items)
              if (family == null || item.family == family)
                _Tile(
                  label: item.name,
                  selected: _picked?.key == item.key,
                  onTap: () => _pick((key: item.key, label: item.name)),
                ),
          ],
        ),
      ],
    );
  }
}

String familyLabel(AppLocalizations l10n, AnnotationDishFamily family) =>
    switch (family) {
      AnnotationDishFamily.sauce => l10n.annotFamilySauce,
      AnnotationDishFamily.grill => l10n.annotFamilyGrill,
      AnnotationDishFamily.starch => l10n.annotFamilyStarch,
      AnnotationDishFamily.fritter => l10n.annotFamilyFritter,
      AnnotationDishFamily.soup => l10n.annotFamilySoup,
      AnnotationDishFamily.street => l10n.annotFamilyStreet,
      _ => l10n.annotFamilyOther,
    };

class _Grid extends StatelessWidget {
  const _Grid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 10.0;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
  });

  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? t.primarySoft : t.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? t.primary : t.lineStrong,
            width: selected ? 2 : 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: text.titleSmall),
                  if (detail case final detail?)
                    Text(
                      detail,
                      style: text.bodySmall?.copyWith(color: t.text2),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

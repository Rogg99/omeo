import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/app/failures.dart';
import 'package:omeo_annot/app/router.dart';
import 'package:omeo_annot/features/dishes/dish_widgets.dart';
import 'package:omeo_annot/features/dishes/dishes_providers.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/buttons.dart';
import 'package:omeo_ui/widgets/charts.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/surfaces.dart';

/// Onglets Aujourd'hui (F1) et Semaine (F2) : grille des plats avec avis.
class DishesScreen extends ConsumerStatefulWidget {
  const DishesScreen({required this.period, super.key});

  final DishPeriod period;

  @override
  ConsumerState<DishesScreen> createState() => _DishesScreenState();
}

class _DishesScreenState extends ConsumerState<DishesScreen> {
  DishFilter? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final week = widget.period == DishPeriod.week;
    final dishes = ref.watch(dishesProvider(widget.period));

    Future<void> refresh() => ref.refresh(dishesProvider(widget.period).future);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              sliver: SliverList.list(
                children: [
                  Text(
                    week
                        ? l10n.annotDishesWeekTitle
                        : l10n.annotDishesTodayTitle,
                    style: text.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.annotHomeRewardRule,
                    style: text.bodySmall?.copyWith(color: context.omeo.text2),
                  ),
                  const SizedBox(height: 12),
                  _Filters(
                    selected: _filter,
                    onSelected: (f) => setState(() => _filter = f),
                  ),
                ],
              ),
            ),
            ...switch (dishes) {
              AsyncData(:final value) => _content(context, value),
              AsyncError(:final error) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _Centered(
                    text: failureMessage(l10n, error),
                    action: l10n.annotHomeRefresh,
                    onAction: refresh,
                  ),
                ),
              ],
              _ => [
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            },
            // Place libre sous le bouton flottant « Annoter ».
            const SliverToBoxAdapter(child: SizedBox(height: 88)),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, AnnotationDishes value) {
    final l10n = AppLocalizations.of(context);
    final week = widget.period == DishPeriod.week;
    final items = [
      for (final dish in value.items)
        if (matchesFilter(dish, _filter)) dish,
    ];
    return [
      if (week && value.aiAccuracyPercent != null)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          sliver: SliverToBoxAdapter(child: _Accuracy(value: value)),
        ),
      if (week && value.confusions.isNotEmpty)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _Confusions(confusions: value.confusions),
          ),
        ),
      if (items.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Centered(
            text: value.items.isEmpty
                ? l10n.annotDishesEmpty
                : l10n.annotDishesEmptyFilter,
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 250,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) =>
                _DishCard(dish: items[i], period: widget.period),
          ),
        ),
    ];
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.selected, required this.onSelected});

  final DishFilter? selected;
  final ValueChanged<DishFilter?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = {
      DishFilter.disputed: l10n.annotDishesFilterDisputed,
      DishFilter.fewReviews: l10n.annotDishesFilterFew,
      DishFilter.isNew: l10n.annotDishesFilterNew,
    };
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final MapEntry(key: filter, value: label) in labels.entries)
          FilterChip(
            label: Text(label),
            selected: selected == filter,
            onSelected: (on) => onSelected(on ? filter : null),
          ),
      ],
    );
  }
}

class _DishCard extends StatelessWidget {
  const _DishCard({required this.dish, required this.period});

  final AnnotationDishSummary dish;
  final DishPeriod period;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '${dish.label}, ${l10n.annotDishesReviews(dish.reviewsCount)}',
      excludeSemantics: true,
      child: Material(
        color: t.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: t.line),
        ),
        child: InkWell(
          onTap: () => context.push(Paths.dish(dish.key, period)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DishThumb(url: dish.thumbUrl),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: DishStateTag(dish.state),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: _Badge('${dish.reviewsCount}'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            dish.label,
                            style: text.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (dish.isNew)
                          Text(
                            l10n.annotDishesIsNew,
                            style: text.labelSmall?.copyWith(
                              color: t.accentText,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AgreementGauge(percent: dish.agreementPercent),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.omeo;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.contrast,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: TextStyle(
            color: t.onContrast,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _Accuracy extends StatelessWidget {
  const _Accuracy({required this.value});

  final AnnotationDishes value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final trend = value.aiAccuracyTrend;
    final daily = List<double>.filled(7, 0);
    for (final dish in value.items) {
      for (var i = 0; i < dish.daily.length && i < daily.length; i++) {
        daily[i] += dish.daily[i];
      }
    }
    return OmeoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.annotDishesAccuracy('${value.aiAccuracyPercent}'),
            style: text.titleMedium,
          ),
          if (trend != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                OmeoIcon(
                  trend >= 0 ? OmeoIcons.trend : OmeoIcons.chevD,
                  size: 18,
                  color: trend >= 0 ? t.primary : t.danger,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.annotDishesTrend(trend > 0 ? '+$trend' : '$trend'),
                    style: text.bodySmall?.copyWith(color: t.text2),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          OmeoLineChart(
            values: daily,
            height: 80,
            semanticLabel: l10n.annotDishesReviewsPerDay,
          ),
        ],
      ),
    );
  }
}

class _Confusions extends StatelessWidget {
  const _Confusions({required this.confusions});

  final List<AnnotationDishesConfusionsInner> confusions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.annotDishesConfusions, style: text.titleMedium),
        const SizedBox(height: 8),
        for (final c in confusions)
          Semantics(
            label: l10n.annotDishesConfusion(
              c.predicted.label,
              c.correct.label,
              '${c.count}',
            ),
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(child: _Pair(ref: c.predicted)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: OmeoIcon(OmeoIcons.arrowR, size: 18),
                  ),
                  Expanded(child: _Pair(ref: c.correct)),
                  const SizedBox(width: 8),
                  Text('×${c.count}', style: text.titleSmall),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair({required this.ref});

  final AnnotationDishRef ref;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: DishThumb(url: ref.thumbUrl, size: 36),
      ),
      const SizedBox(width: 6),
      Flexible(child: Text(ref.label, overflow: TextOverflow.ellipsis)),
    ],
  );
}

class _Centered extends StatelessWidget {
  const _Centered({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(text, textAlign: TextAlign.center),
        if (action case final action?) ...[
          const SizedBox(height: 16),
          OmeoButton(
            label: action,
            variant: OmeoButtonVariant.outline,
            onPressed: onAction,
          ),
        ],
      ],
    ),
  );
}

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
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/progress.dart';
import 'package:omeo_ui/widgets/surfaces.dart';

/// Détail d'un plat (F3) : galerie, répartition des avis, règles actives.
class DishScreen extends ConsumerWidget {
  const DishScreen({required this.dishKey, required this.period, super.key});

  final String dishKey;
  final DishPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(dishProvider((dishKey, period)));
    return Scaffold(
      appBar: AppBar(title: Text(detail.value?.label ?? '')),
      body: switch (detail) {
        AsyncData(:final value) => _Detail(detail: value),
        AsyncError(:final error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              failureMessage(l10n, error),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: OmeoButton(
          label: l10n.annotDishAnnotate,
          icon: OmeoIcons.play,
          onPressed: () => context.push(Paths.reviewOf(dishKey)),
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.detail});

  final AnnotationDishDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final breakdown = detail.breakdown;
    final total = detail.reviewsCount == 0 ? 1 : detail.reviewsCount;
    final bars = <(String, int, Color)>[
      (l10n.annotDishConfirmed, breakdown.confirmed, t.primary),
      for (final c in breakdown.corrections)
        (l10n.annotDishCorrected(c.label), c.count, t.danger),
      if (breakdown.unusable > 0)
        (l10n.annotDishUnusable, breakdown.unusable, t.text3),
      if (breakdown.skipped > 0)
        (l10n.annotDishSkipped, breakdown.skipped, t.lineStrong),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            DishStateTag(detail.state),
            const SizedBox(width: 8),
            Text(
              l10n.annotDishesReviews(detail.reviewsCount),
              style: text.bodyMedium?.copyWith(color: t.text2),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (detail.photos.isNotEmpty) ...[
          Text(l10n.annotDishPhotos, style: text.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: detail.photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: DishThumb(url: detail.photos[i].thumbUrl, size: 120),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
        Text(l10n.annotDishBreakdown, style: text.titleMedium),
        const SizedBox(height: 8),
        OmeoCard(
          child: Column(
            children: [
              for (final (label, count, color) in bars)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: MacroRow(
                    label: label,
                    valueText: '$count',
                    progress: count / total,
                    color: color,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(l10n.annotDishRules, style: text.titleMedium),
        const SizedBox(height: 8),
        if (detail.rules.isEmpty)
          Text(
            l10n.annotDishNoRules,
            style: text.bodyMedium?.copyWith(color: t.text2),
          )
        else
          for (final rule in detail.rules)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OmeoCard(
                child: Text(
                  l10n.annotDishRule(
                    rule.correctLabel,
                    '${rule.support}',
                    '${rule.agreementPercent}',
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/content/application/content_controller.dart';
import 'package:omeo/features/content/presentation/plants_screen.dart'
    show plantTagTone, plantTags;
import 'package:omeo/features/content/presentation/recipes_screen.dart'
    show RecipeCard;
import 'package:omeo/features/content/presentation/remote_image.dart';
import 'package:omeo_api/omeo_api.dart' show PlantDetail;

/// Fiche plante (PLA-02) : usage traditionnel et bienfaits dépliables ;
/// précautions et contre-indications toujours visibles ; mention en bas.
class PlantScreen extends ConsumerStatefulWidget {
  const PlantScreen({
    required this.plantId,
    required this.onBack,
    required this.onRecipe,
    super.key,
  });

  final String plantId;
  final VoidCallback onBack;
  final ValueChanged<String> onRecipe;

  @override
  ConsumerState<PlantScreen> createState() => _PlantScreenState();
}

class _PlantScreenState extends ConsumerState<PlantScreen> {
  bool? _favorite;

  Future<void> _toggleFavorite(PlantDetail plant) async {
    final next = !(_favorite ?? plant.isFavorite ?? false);
    setState(() => _favorite = next);
    unawaited(HapticFeedback.selectionClick());
    try {
      await ref
          .read(contentActionsProvider)
          .setPlantFavorite(plant.id, favorite: next);
    } on ApiFailure {
      if (mounted) setState(() => _favorite = !next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final plant = ref.watch(plantProvider(widget.plantId));
    return Scaffold(
      body: switch (plant) {
        AsyncValue(value: final p?) => _Content(
          plant: p,
          favorite: _favorite ?? p.isFavorite ?? false,
          onBack: widget.onBack,
          onFavorite: () => unawaited(_toggleFavorite(p)),
          onRecipe: widget.onRecipe,
        ),
        AsyncValue(:final error?) => SafeArea(
          child: Column(
            children: [
              OmeoTopBar(
                title: '',
                backLabel: l.commonActionBack,
                onBack: widget.onBack,
              ),
              Expanded(
                child: EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appContentPlantError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(plantProvider(widget.plantId)),
                ),
              ),
            ],
          ),
        ),
        _ => const Center(child: OmeoSpinner()),
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.plant,
    required this.favorite,
    required this.onBack,
    required this.onFavorite,
    required this.onRecipe,
  });

  final PlantDetail plant;
  final bool favorite;
  final VoidCallback onBack;
  final VoidCallback onFavorite;
  final ValueChanged<String> onRecipe;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final tags = (plant.tags ?? const []).where(plantTags.contains);
    final contraindications = [
      for (final c in [...?plant.contraindications]) ?c.label,
    ];
    final recipes = plant.relatedRecipes ?? const [];

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              RemoteImage(plant.image, height: 280, width: double.infinity),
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
              Semantics(
                header: true,
                child: Text(plant.commonName, style: text.headlineMedium),
              ),
              Text(
                plant.scientificName,
                style: text.bodySmall?.copyWith(
                  color: t.text2,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: OmeoTokens.space3),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tag in tags)
                    OmeoTag(l.appContentPlantTag(tag), tone: plantTagTone(tag)),
                ],
              ),
              const SizedBox(height: OmeoTokens.space4),
              _Section(
                title: l.appContentTraditionalUse,
                body: plant.traditionalUse,
                tone: OmeoTone.accent,
              ),
              _Section(
                title: l.appContentBenefits,
                body: plant.nutritionalBenefits,
                tone: OmeoTone.primary,
              ),
              _Section(
                title: l.appContentPrecautions,
                body: [
                  plant.precautions,
                  if (contraindications.isNotEmpty)
                    [
                      l.appContentContraindications,
                      contraindications.join(', '),
                    ].join(' : '),
                ].join('\n\n'),
                tone: OmeoTone.warning,
                alwaysOpen: true,
              ),
              const SizedBox(height: OmeoTokens.space2),
              OmeoCard(
                variant: OmeoCardVariant.sunk,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OmeoIcon(OmeoIcons.info, color: t.text2),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(plant.disclaimer, style: text.bodySmall),
                    ),
                  ],
                ),
              ),
              if (recipes.isNotEmpty) ...[
                const SizedBox(height: OmeoTokens.space6),
                SectionTitle(l.appContentRelatedRecipes(plant.commonName)),
                const SizedBox(height: OmeoTokens.space3),
                SizedBox(
                  height: 200,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recipes.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => SizedBox(
                      width: 200,
                      child: RecipeCard(
                        recipe: recipes[i],
                        onTap: () => onRecipe(recipes[i].id),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Section dépliable ; les précautions restent toujours ouvertes.
class _Section extends StatefulWidget {
  const _Section({
    required this.title,
    required this.body,
    required this.tone,
    this.alwaysOpen = false,
  });

  final String title;
  final String body;
  final OmeoTone tone;
  final bool alwaysOpen;

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final open = widget.alwaysOpen || _open;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(widget.title, style: text.titleMedium),
                ),
              ),
              if (!widget.alwaysOpen)
                OmeoIconButton(
                  icon: open ? OmeoIcons.minus : OmeoIcons.plus,
                  small: true,
                  semanticLabel: open
                      ? l.appContentCollapse
                      : l.appContentExpand,
                  onPressed: () => setState(() => _open = !_open),
                )
              else
                BadgeIcon(
                  OmeoIcons.alert,
                  tone: widget.tone,
                  size: BadgeSize.small,
                ),
            ],
          ),
          const SizedBox(height: OmeoTokens.space2),
          Text(
            widget.body,
            style: text.bodySmall?.copyWith(color: t.text2),
            maxLines: open ? null : 2,
            overflow: open ? null : TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

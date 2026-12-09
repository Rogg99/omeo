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
import 'package:omeo_api/omeo_api.dart' show PlantSummary;

/// Étiquettes connues des plantes, avec leur ton.
const plantTags = ['nutritional_support', 'traditional_use', 'caution'];

OmeoTone plantTagTone(String tag) => switch (tag) {
  'caution' => OmeoTone.warning,
  'traditional_use' => OmeoTone.accent,
  _ => OmeoTone.primary,
};

/// Destinations de PLA-01, fournies par le routeur.
typedef PlantsNavigation = ({
  VoidCallback onBack,
  ValueChanged<PlantSummary> onPlant,
  VoidCallback onPrevention,
});

/// Plantes & nutrition (PLA-01) : liste visuelle, étiquettes, recherche et
/// favoris, avec la mention « informatif » toujours visible.
class PlantsScreen extends ConsumerStatefulWidget {
  const PlantsScreen({required this.navigation, super.key});

  final PlantsNavigation navigation;

  @override
  ConsumerState<PlantsScreen> createState() => _PlantsScreenState();
}

class _PlantsScreenState extends ConsumerState<PlantsScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String? _query;
  String? _tag;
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
      tag: _tag,
      favorites: _favorites,
    );
    final plants = ref.watch(plantsProvider(filter));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appContentPlants,
              backLabel: l.commonActionBack,
              onBack: widget.navigation.onBack,
              trailing: OmeoIconButton(
                icon: OmeoIcons.shield,
                semanticLabel: l.appContentPrevention,
                onPressed: widget.navigation.onPrevention,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  OmeoBanner(
                    icon: OmeoIcons.info,
                    child: Text(l.appContentPlantsDisclaimer),
                  ),
                  const SizedBox(height: OmeoTokens.space3),
                  OmeoTextField(
                    controller: _search,
                    hint: l.appContentSearchPlants,
                    icon: OmeoIcons.search,
                    textInputAction: TextInputAction.search,
                    onChanged: _onQuery,
                  ),
                  const SizedBox(height: OmeoTokens.space3),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OmeoChip(
                        label: l.appContentFilterAll,
                        selected: _tag == null && !_favorites,
                        onTap: () => setState(() {
                          _tag = null;
                          _favorites = false;
                        }),
                      ),
                      OmeoChip(
                        label: l.appContentFavorites,
                        selected: _favorites,
                        icon: OmeoIcons.heart,
                        onTap: () => setState(() => _favorites = !_favorites),
                      ),
                      for (final tag in plantTags)
                        OmeoChip(
                          label: l.appContentPlantTag(tag),
                          selected: _tag == tag,
                          onTap: () => setState(
                            () => _tag = _tag == tag ? null : tag,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: OmeoTokens.space4),
                  ...switch (plants) {
                    AsyncValue(value: final list?) when list.isEmpty => [
                      EmptyState(
                        icon: OmeoIcons.leaf,
                        title: l.appContentPlantsEmpty,
                      ),
                    ],
                    AsyncValue(value: final list?) => [
                      for (final p in list) ...[
                        _PlantCard(
                          plant: p,
                          onTap: () => widget.navigation.onPlant(p),
                        ),
                        const SizedBox(height: OmeoTokens.space3),
                      ],
                    ],
                    AsyncValue(:final error?) => [
                      EmptyState(
                        icon: OmeoIcons.alert,
                        title: l.appContentPlantsError,
                        message: failureMessage(l, error),
                        actionLabel: l.commonActionRetry,
                        onAction: () => ref.invalidate(plantsProvider(filter)),
                      ),
                    ],
                    _ => [
                      for (var i = 0; i < 3; i++) ...[
                        const Skeleton(height: 110, radius: OmeoTokens.rLg),
                        const SizedBox(height: OmeoTokens.space3),
                      ],
                    ],
                  },
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlantCard extends StatelessWidget {
  const _PlantCard({required this.plant, required this.onTap});

  final PlantSummary plant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final tags = (plant.tags ?? const []).where(plantTags.contains);
    return OmeoCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: plant.commonName,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadiusDirectional.horizontal(
                start: Radius.circular(OmeoTokens.rLg),
              ).resolve(Directionality.of(context)),
              child: RemoteImage(plant.image, width: 110),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plant.commonName, style: text.titleMedium),
                    Text(
                      plant.scientificName,
                      style: text.labelSmall?.copyWith(
                        color: t.text3,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: OmeoTokens.space2),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in tags)
                          OmeoTag(
                            l.appContentPlantTag(tag),
                            tone: plantTagTone(tag),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

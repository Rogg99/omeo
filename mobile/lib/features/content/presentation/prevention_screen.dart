import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/content/application/content_controller.dart';
import 'package:omeo_api/omeo_api.dart'
    show PreventionOverview, PreventionOverviewStateEnum, UserTip;

/// Destinations de la prévention, fournies par le routeur.
typedef PreventionNavigation = ({
  VoidCallback onBack,
  ValueChanged<String> onRecipe,
  ValueChanged<String> onPlant,

  /// « Scanner un repas » (PRV-02).
  VoidCallback onScan,

  /// Bilan de la semaine réservé à Plus.
  VoidCallback onPlus,
});

/// Icône et ton d'un conseil selon son sujet.
(OmeoIcons, OmeoTone) tipStyle(String topic) => switch (topic) {
  'salt' => (OmeoIcons.salt, OmeoTone.warning),
  'water' => (OmeoIcons.drop, OmeoTone.info),
  'fiber' => (OmeoIcons.leaf, OmeoTone.primary),
  'sugar' => (OmeoIcons.cup, OmeoTone.accent),
  _ => (OmeoIcons.shield, OmeoTone.neutral),
};

/// Prévention personnalisée (PRV-01) : conseils déclenchés par l'API, chacun
/// renvoyant vers des recettes ou des plantes. Sans données suffisantes,
/// invitation à scanner un premier repas (PRV-02).
class PreventionScreen extends ConsumerWidget {
  const PreventionScreen({required this.navigation, super.key});

  final PreventionNavigation navigation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final prevention = ref.watch(preventionProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appContentPrevention,
              backLabel: l.commonActionBack,
              onBack: navigation.onBack,
            ),
            Expanded(
              child: switch (prevention) {
                AsyncValue(value: final p?)
                    when p.state == PreventionOverviewStateEnum.notEnoughData =>
                  _NotEnoughData(overview: p, navigation: navigation),
                AsyncValue(value: final p?) => _Tips(
                  overview: p,
                  navigation: navigation,
                  onRead: (id) => unawaited(
                    ref.read(contentActionsProvider).markTipRead(id),
                  ),
                ),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appContentPreventionError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(preventionProvider),
                ),
                _ => ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      const Skeleton(height: 120, radius: OmeoTokens.rLg),
                      const SizedBox(height: 10),
                    ],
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

class _Tips extends StatelessWidget {
  const _Tips({
    required this.overview,
    required this.navigation,
    required this.onRead,
  });

  final PreventionOverview overview;
  final PreventionNavigation navigation;
  final ValueChanged<String> onRead;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        if (overview.weeklyReportLocked ?? false) ...[
          OmeoCard(
            variant: OmeoCardVariant.black,
            onTap: navigation.onPlus,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.appContentWeeklyReportLocked,
                    style: text.titleSmall?.copyWith(
                      color: OmeoTokens.cream50,
                    ),
                  ),
                ),
                OmeoTag.plus(l.appHomePlusTag),
              ],
            ),
          ),
          const SizedBox(height: OmeoTokens.space6),
        ],
        Eyebrow(l.appContentNewTips),
        const SizedBox(height: OmeoTokens.space2),
        if (overview.tips.isEmpty)
          EmptyState(icon: OmeoIcons.shieldCheck, title: l.appContentTipsEmpty),
        for (final tip in overview.tips) ...[
          TipCard(tip: tip, navigation: navigation, onRead: onRead),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// Un conseil : sujet, texte, lien vers une recette ou une plante utile.
class TipCard extends StatelessWidget {
  const TipCard({
    required this.tip,
    required this.navigation,
    required this.onRead,
    super.key,
  });

  final UserTip tip;
  final PreventionNavigation navigation;
  final ValueChanged<String> onRead;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final (icon, tone) = tipStyle(tip.topic);
    final recipe = tip.relatedRecipes?.firstOrNull;
    final plant = tip.relatedPlants?.firstOrNull;

    void open(VoidCallback go) {
      if (!(tip.read ?? true)) onRead(tip.id);
      go();
    }

    return OmeoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BadgeIcon(icon, tone: tone),
              const SizedBox(width: OmeoTokens.space3),
              Expanded(child: Text(tip.title, style: text.titleSmall)),
              if (!(tip.read ?? true))
                OmeoTag(l.appContentNewTip, tone: OmeoTone.accent),
            ],
          ),
          const SizedBox(height: OmeoTokens.space2),
          Text(tip.body, style: text.bodySmall?.copyWith(color: t.text2)),
          if (recipe != null || plant != null) ...[
            const SizedBox(height: OmeoTokens.space1),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OmeoButton(
                label: recipe != null
                    ? l.appContentUsefulRecipes
                    : l.appContentUsefulPlants,
                trailingIcon: OmeoIcons.arrowR,
                variant: OmeoButtonVariant.ghost,
                size: OmeoButtonSize.small,
                expand: false,
                onPressed: () => open(
                  recipe != null
                      ? () => navigation.onRecipe(recipe.id)
                      : () => navigation.onPlant(plant!.id),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// PRV-02 : pas assez de données, invitation à scanner et conseils de base.
class _NotEnoughData extends StatelessWidget {
  const _NotEnoughData({required this.overview, required this.navigation});

  final PreventionOverview overview;
  final PreventionNavigation navigation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 32),
      children: [
        const Center(
          child: BadgeIcon(
            OmeoIcons.shield,
            tone: OmeoTone.info,
            size: BadgeSize.large,
            round: true,
          ),
        ),
        const SizedBox(height: OmeoTokens.space5),
        Semantics(
          header: true,
          child: Text(
            l.appContentNoDataTitle,
            style: text.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: OmeoTokens.space2),
        Text(
          l.appContentNoDataBody,
          style: text.bodyMedium?.copyWith(color: t.text2),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: OmeoTokens.space6),
        Center(
          child: OmeoButton(
            label: l.appContentScan,
            icon: OmeoIcons.camera,
            size: OmeoButtonSize.medium,
            expand: false,
            onPressed: navigation.onScan,
          ),
        ),
        if (overview.tips.isNotEmpty) ...[
          const SizedBox(height: OmeoTokens.space8),
          Eyebrow(l.appContentBasics),
          const SizedBox(height: OmeoTokens.space2),
          OmeoList(
            children: [
              for (final tip in overview.tips)
                OmeoListTile(
                  icon: tipStyle(tip.topic).$1,
                  title: tip.title,
                  subtitle: tip.body,
                  showChevron: false,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/surfaces.dart';

/// Couleur d'un palier de fiabilité (F10, F14).
OmeoTone tierTone(AnnotatorTier tier) => switch (tier) {
  AnnotatorTier.good => OmeoTone.primary,
  AnnotatorTier.watch => OmeoTone.warning,
  AnnotatorTier.retrain || AnnotatorTier.suspended => OmeoTone.danger,
  AnnotatorTier.calibrating => OmeoTone.info,
};

String tierLabel(AppLocalizations l10n, AnnotatorTier tier) => switch (tier) {
  AnnotatorTier.calibrating => l10n.annotReliabilityTierCalibrating,
  AnnotatorTier.good => l10n.annotReliabilityTierGood,
  AnnotatorTier.watch => l10n.annotReliabilityTierWatch,
  AnnotatorTier.retrain => l10n.annotReliabilityTierRetrain,
  AnnotatorTier.suspended => l10n.annotReliabilityTierSuspended,
};

/// Pastille du palier, toujours visible en tête de la série (F14).
class TierTag extends StatelessWidget {
  const TierTag(this.tier, {super.key});

  final AnnotatorTier tier;

  @override
  Widget build(BuildContext context) => OmeoTag(
    tierLabel(AppLocalizations.of(context), tier),
    tone: tierTone(tier),
    icon: OmeoIcons.shieldCheck,
  );
}

/// Bandeau de remise à niveau : les avis ne comptent plus, progression des
/// cartes guidées.
class RetrainBanner extends StatelessWidget {
  const RetrainBanner(this.retrain, {super.key});

  final AnnotatorReliabilityRetrain retrain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final required = '${retrain.required_}';
    return OmeoBanner(
      icon: OmeoIcons.alert,
      tone: OmeoTone.warning,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.annotReliabilityRetrainTitle,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(l10n.annotReliabilityRetrainBody(required)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: retrain.passed / retrain.required_,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.annotReliabilityRetrainProgress('${retrain.passed}', required),
          ),
        ],
      ),
    );
  }
}

/// Carte de l'onglet Moi : cercle du score coloré selon le palier, avis
/// jugés, et l'explication du palier.
class ReliabilityCard extends StatelessWidget {
  const ReliabilityCard(this.reliability, {super.key});

  final AnnotatorReliability reliability;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final tier = reliability.tier;
    final color = toneColors(t, tierTone(tier)).foreground;
    final score = reliability.scorePercent;
    final missing = reliability.calibrationMin - reliability.judgedCount;
    final body = switch (tier) {
      AnnotatorTier.calibrating => l10n.annotReliabilityCalibratingBody(
        '${missing < 1 ? 1 : missing}',
      ),
      AnnotatorTier.good => l10n.annotReliabilityGoodBody,
      AnnotatorTier.watch => l10n.annotReliabilityWatchBody,
      AnnotatorTier.retrain || AnnotatorTier.suspended => null,
    };

    return OmeoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.annotReliabilityTitle, style: text.titleMedium),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox.square(
                dimension: 84,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: (score ?? 0) / 100,
                      strokeWidth: 8,
                      color: color,
                      backgroundColor: t.surface2,
                    ),
                    Center(
                      child: Text(
                        score == null ? '–' : '$score %',
                        style: text.titleLarge?.copyWith(color: color),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TierTag(tier),
                    const SizedBox(height: 8),
                    Text(
                      l10n.annotReliabilityJudged(reliability.judgedCount),
                      style: text.bodySmall?.copyWith(color: t.text2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (body != null) ...[
            const SizedBox(height: 12),
            Text(body, style: text.bodyMedium),
          ],
          if (reliability.retrain case final retrain?) ...[
            const SizedBox(height: 12),
            RetrainBanner(retrain),
          ],
        ],
      ),
    );
  }
}

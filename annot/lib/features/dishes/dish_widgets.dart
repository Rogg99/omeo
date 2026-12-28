import 'package:flutter/material.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/progress.dart';

/// Vignette d'un plat : copie anonymisée, ou pictogramme si aucune photo.
class DishThumb extends StatelessWidget {
  const DishThumb({required this.url, this.size, super.key});

  final String? url;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final t = context.omeo;
    final placeholder = ColoredBox(
      color: t.surface2,
      child: Center(child: OmeoIcon(OmeoIcons.utensils, color: t.text3)),
    );
    final image = url == null
        ? placeholder
        : Image.network(
            url!,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => placeholder,
          );
    return SizedBox(width: size, height: size, child: image);
  }
}

/// Pastille d'état : consensus, en cours, à trancher (couleur et texte).
class DishStateTag extends StatelessWidget {
  const DishStateTag(this.state, {super.key});

  final AnnotationDishState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final (label, color, background) = switch (state) {
      AnnotationDishState.consensus => (
        l10n.annotDishesStateConsensus,
        t.primaryText,
        t.primarySoft,
      ),
      AnnotationDishState.disputed => (
        l10n.annotDishesStateDisputed,
        t.danger,
        t.dangerSoft,
      ),
      _ => (l10n.annotDishesStateInProgress, t.text, t.warningSoft),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Jauge d'accord : part des confirmations parmi confirmations et corrections.
class AgreementGauge extends StatelessWidget {
  const AgreementGauge({required this.percent, super.key});

  final int? percent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final value = percent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OmeoBar(
          progress: (value ?? 0) / 100,
          thickness: BarThickness.thin,
          color: t.primary,
          trackColor: value == null ? t.surface2 : t.dangerSoft,
        ),
        if (value != null) ...[
          const SizedBox(height: 4),
          Text(
            l10n.annotDishesAgreement('$value'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: t.text2,
            ),
          ),
        ],
      ],
    );
  }
}

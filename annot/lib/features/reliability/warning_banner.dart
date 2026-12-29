import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo_annot/features/reliability/reliability_widgets.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/surfaces.dart';

/// Avertissements de l'annotateur (F14), relus à chaque série.
final FutureProvider<AnnotatorWarnings> warningsProvider =
    FutureProvider.autoDispose<AnnotatorWarnings>(
      (ref) => ref.watch(annotRepositoryProvider).warnings(),
    );

/// Phrase expliquée d'un avertissement ; null pour la suspension, qui a son
/// propre écran.
String? warningText(AppLocalizations l10n, AnnotatorWarning warning) {
  String param(String key) => '${warning.params[key] ?? '–'}';
  return switch (warning.kind) {
    AnnotatorWarningKind.tierWatch => l10n.annotWarningTierWatch(
      param('score_percent'),
    ),
    AnnotatorWarningKind.tooFast => l10n.annotWarningTooFast(param('count')),
    AnnotatorWarningKind.sameAnswers => l10n.annotWarningSameAnswers(
      param('count'),
    ),
    AnnotatorWarningKind.retrain => l10n.annotWarningRetrain(
      param('score_percent'),
    ),
    AnnotatorWarningKind.tierUp => l10n.annotWarningTierUp,
    AnnotatorWarningKind.suspended => null,
  };
}

/// Dernier avertissement non lu, en haut de la file et de l'onglet Moi.
/// Jamais bloquant : « J'ai compris » le marque lu.
class WarningBanner extends ConsumerWidget {
  const WarningBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final warnings = ref.watch(warningsProvider).value?.warnings ?? const [];
    final warning = warnings.where((w) => !w.read).firstOrNull;
    final message = warning == null ? null : warningText(l10n, warning);
    if (warning == null || message == null) return const SizedBox.shrink();
    final positive = warning.kind == AnnotatorWarningKind.tierUp;

    Future<void> dismiss() async {
      try {
        await ref.read(annotRepositoryProvider).markWarningsRead();
      } on Object {
        return; // réessayé à la prochaine lecture
      }
      ref.invalidate(warningsProvider);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: OmeoBanner(
        icon: positive ? OmeoIcons.trophy : OmeoIcons.alert,
        tone: positive ? OmeoTone.primary : OmeoTone.warning,
        trailing: TextButton(
          onPressed: () => unawaited(dismiss()),
          child: Text(l10n.annotWarningDismiss),
        ),
        child: Text(message),
      ),
    );
  }
}

/// Courbe du score sur 4 semaines (F14) : une barre par jour, colorée selon
/// le palier.
class ReliabilityHistory extends StatelessWidget {
  const ReliabilityHistory(this.days, {super.key});

  final List<AnnotatorStatsReliabilityHistoryInner> days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final scored = days.where((d) => d.scorePercent != null).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.annotStatsHistoryTitle, style: text.titleSmall),
        const SizedBox(height: 8),
        if (scored.isEmpty)
          Text(
            l10n.annotStatsHistoryEmpty,
            style: text.bodySmall?.copyWith(color: t.text2),
          )
        else
          Semantics(
            label:
                '${l10n.annotStatsHistoryTitle} : '
                '${scored.last.scorePercent} %',
            child: SizedBox(
              height: 56,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in scored)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: FractionallySizedBox(
                          heightFactor: (day.scorePercent! / 100).clamp(
                            0.05,
                            1.0,
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: toneColors(
                                t,
                                tierTone(day.tier),
                              ).foreground,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:omeo_annot/features/reliability/reliability_widgets.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/buttons.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/surfaces.dart';

/// Profil d'annotateur : statut, fiabilité (F10, F14). Les gains arrivent
/// avec F15.
class MeScreen extends ConsumerWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider).value;
    if (session is! ReadyState) return const SizedBox.shrink();
    final annotator = session.annotator;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final active = annotator.status == AnnotatorStatusEnum.active;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: ref.read(sessionProvider.notifier).refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            Text(l10n.annotMeTitle, style: text.headlineMedium),
            const SizedBox(height: 20),
            OmeoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OmeoTag(
                    active
                        ? l10n.annotMeStatusActive
                        : l10n.annotMeStatusSuspended,
                    tone: active ? OmeoTone.primary : OmeoTone.danger,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.annotHomeCountry(annotator.country),
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.annotMeSince(
                      DateFormat.yMMMMd(
                        locale,
                      ).format(annotator.since.toLocal()),
                    ),
                    style: text.bodySmall?.copyWith(color: t.text2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ReliabilityCard(annotator.reliability),
            const SizedBox(height: 24),
            OmeoButton(
              label: l10n.annotMeLogout,
              variant: OmeoButtonVariant.outline,
              icon: OmeoIcons.logout,
              onPressed: () => ref.read(sessionProvider.notifier).logout(),
            ),
          ],
        ),
      ),
    );
  }
}

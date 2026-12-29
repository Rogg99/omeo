import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:omeo_annot/app/router.dart';
import 'package:omeo_annot/features/home/stats_card.dart';
import 'package:omeo_annot/features/payroll/payout_screen.dart';
import 'package:omeo_annot/features/payroll/payroll_card.dart';
import 'package:omeo_annot/features/reliability/reliability_widgets.dart';
import 'package:omeo_annot/features/reliability/warning_banner.dart';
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
        onRefresh: () async {
          ref
            ..invalidate(statsProvider)
            ..invalidate(payrollProvider)
            ..invalidate(payoutMethodProvider)
            ..invalidate(warningsProvider);
          await ref.read(sessionProvider.notifier).refresh();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            Text(l10n.annotMeTitle, style: text.headlineMedium),
            const SizedBox(height: 12),
            if (active) const WarningBanner(),
            const SizedBox(height: 8),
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
            const SizedBox(height: 16),
            const StatsCard(),
            const SizedBox(height: 16),
            const PayrollCard(),
            const SizedBox(height: 16),
            OmeoCard(
              onTap: () => context.push(Paths.fieldPhoto),
              child: Row(
                children: [
                  const BadgeIcon(OmeoIcons.camera),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.annotFieldEntryTitle, style: text.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          l10n.annotFieldEntryBody,
                          style: text.bodySmall?.copyWith(color: t.text2),
                        ),
                      ],
                    ),
                  ),
                  OmeoIcon(OmeoIcons.chevR, color: t.text3, mirrorInRtl: true),
                ],
              ),
            ),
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

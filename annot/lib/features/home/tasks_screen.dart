import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/app/router.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/buttons.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/surfaces.dart';

/// Accueil : la tâche disponible et la règle de rémunération.
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider).value;
    final country = session is ReadyState ? session.annotator.country : '';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          Text(
            l10n.annotHomeCountry(country),
            style: text.bodyMedium?.copyWith(color: t.text2),
          ),
          const SizedBox(height: 4),
          Text(l10n.annotHomeTitle, style: text.headlineMedium),
          const SizedBox(height: 20),
          OmeoCard(
            variant: OmeoCardVariant.black,
            child: Row(
              children: [
                OmeoIcon(OmeoIcons.dollar, color: t.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.annotHomeRewardRule,
                    style: text.titleSmall?.copyWith(color: t.onContrast),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OmeoCard(
            onTap: () => context.push(Paths.review),
            semanticLabel: l10n.annotHomeVerifyTitle,
            child: Row(
              children: [
                const BadgeIcon(OmeoIcons.checklist),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.annotHomeVerifyTitle, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        l10n.annotHomeVerifyBody,
                        style: text.bodySmall?.copyWith(color: t.text2),
                      ),
                    ],
                  ),
                ),
                Text(
                  r'0,02 $',
                  style: text.titleSmall?.copyWith(color: t.accentText),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OmeoButton(
            label: l10n.annotHomeStart,
            icon: OmeoIcons.play,
            onPressed: () => context.push(Paths.review),
          ),
        ],
      ),
    );
  }
}

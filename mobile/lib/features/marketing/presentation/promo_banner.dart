import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/core/l10n/formatters.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/offline/offline_image.dart';
import 'package:omeo/features/marketing/data/marketing_repository.dart';
import 'package:omeo/features/marketing/domain/current_promo.dart';
import 'package:omeo/features/notifications/notifications_routes.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/theme/tokens.g.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// Code de la promotion fermée pour cette session : elle ne revient qu'au
/// prochain lancement.
class PromoDismissed extends Notifier<String?> {
  @override
  String? build() => null;

  // ignore: use_setters_to_change_properties - action de l'usager, pas un état lu
  void dismiss(String code) => state = code;
}

final promoDismissedProvider = NotifierProvider<PromoDismissed, String?>(
  PromoDismissed.new,
);

/// Promotion du temps fort en cours, en haut de l'accueil : affiche, remise,
/// échéance, et l'écran choisi par l'équipe (le forfait par défaut).
class PromoBanner extends ConsumerWidget {
  const PromoBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promo = ref.watch(currentPromoProvider).value;
    if (promo == null || ref.watch(promoDismissedProvider) == promo.code) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: _PromoCard(
        promo: promo,
        onDismiss: () =>
            ref.read(promoDismissedProvider.notifier).dismiss(promo.code),
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.promo, required this.onDismiss});

  final CurrentPromo promo;
  final VoidCallback onDismiss;

  void _open(BuildContext context) {
    final path = notificationPath(promo.deeplink) ?? '/plus';
    unawaited(context.push(path));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final poster = promo.posterUrl;
    return Semantics(
      container: true,
      label: promo.title,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(OmeoTokens.rLg),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.surface,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(OmeoTokens.rLg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (poster != null)
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: OfflineImage(
                    poster,
                    placeholder: ColoredBox(color: t.primarySoft),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 8, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        OmeoTag(promo.label, tone: OmeoTone.accent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l.appPromoUntil(context.shortDate(promo.endsOn)),
                            style: text.labelSmall?.copyWith(color: t.text3),
                          ),
                        ),
                        OmeoIconButton(
                          icon: OmeoIcons.x,
                          small: true,
                          ghost: true,
                          semanticLabel: l.commonActionClose,
                          onPressed: onDismiss,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(promo.title, style: text.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            promo.message,
                            style: text.bodyMedium?.copyWith(color: t.text2),
                          ),
                          const SizedBox(height: 12),
                          OmeoButton(
                            label: l.appPromoCta,
                            size: OmeoButtonSize.medium,
                            expand: false,
                            onPressed: () => _open(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/platform/external_links.dart';
import 'package:omeo/features/meals/application/meal_controller.dart';
import 'package:omeo/features/profile/application/profile_controllers.dart';
import 'package:omeo/features/profile/presentation/goal_labels.dart';
import 'package:omeo/features/profile/presentation/profile_widgets.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/theme/tokens.g.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// Confidentialité et consentements (PRF-09) : documents acceptés,
/// consentements facultatifs, export des données.
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({required this.openDocument, super.key});

  /// Ouvre un document légal (`terms`, `privacy`…).
  final ValueChanged<String> openDocument;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SettingsPage(
      title: l.appProfilePrivacyTitle,
      children: [
        AsyncSection<ListConsents200Response>(
          provider: consentsProvider,
          errorTitle: l.appProfileLoadError,
          onRetry: () => ref.invalidate(consentsProvider),
          skeletonHeight: 320,
          builder: (context, consents) => _Consents(
            consents: consents.consents,
            openDocument: openDocument,
          ),
        ),
        const SizedBox(height: OmeoTokens.space4),
        const _ExportCard(),
      ],
    );
  }
}

class _Consents extends ConsumerWidget {
  const _Consents({required this.consents, required this.openDocument});

  final List<ConsentState> consents;
  final ValueChanged<String> openDocument;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final writing = ref.watch(consentWriterProvider).isLoading;
    ConsentState? of(ConsentKind kind) =>
        consents.where((c) => c.kind == kind).firstOrNull;
    final documents = [
      for (final kind in [ConsentKind.terms, ConsentKind.privacy]) ?of(kind),
    ].where((c) => c.granted);
    final marketing = of(ConsentKind.marketing);
    final photoTraining = of(ConsentKind.photoTraining);
    final contributions = ref.watch(contributionsProvider).value ?? 0;

    Future<void> setConsent(ConsentKind kind, {required bool granted}) async {
      final ok = await ref
          .read(consentWriterProvider.notifier)
          .set(kind, granted: granted);
      if (!context.mounted) return;
      showOmeoToast(
        context,
        ok
            ? l.appProfileConsentSaved
            : failureMessage(l, ref.read(consentWriterProvider).error!),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(l.appProfileDocuments, first: true),
        OmeoList(
          children: [
            for (final c in documents)
              OmeoListTile(
                icon: OmeoIcons.file,
                iconTone: OmeoTone.neutral,
                title: l.appProfileDocument(c.kind.value),
                subtitle: c.version == null
                    ? null
                    : l.appProfileDocumentAccepted(
                        c.version!,
                        context.mediumDate(c.updatedAt.toLocal()),
                      ),
                trailing: OmeoIcon(
                  OmeoIcons.arrowUR,
                  size: 20,
                  color: context.omeo.text3,
                  mirrorInRtl: true,
                ),
                onTap: () => openDocument(c.kind.value),
              ),
          ],
        ),
        GroupLabel(l.appProfileConsents),
        OmeoList(
          children: [
            OmeoListTile(
              icon: OmeoIcons.heart,
              iconTone: OmeoTone.neutral,
              title: l.appProfileConsentHealth,
              subtitle: l.appProfileConsentHealthSub,
              showChevron: false,
              trailing: OmeoTag(
                l.appProfileConsentRequired,
                tone: OmeoTone.neutral,
              ),
            ),
            OmeoListTile(
              icon: OmeoIcons.megaphone,
              iconTone: OmeoTone.neutral,
              title: l.appProfileConsentMarketing,
              subtitle: l.appProfileConsentMarketingSub,
              showChevron: false,
              trailing: OmeoSwitch(
                value: marketing?.granted ?? false,
                semanticLabel: l.appProfileConsentMarketing,
                onChanged: writing || marketing?.withdrawable == false
                    ? null
                    : (value) => unawaited(
                        setConsent(ConsentKind.marketing, granted: value),
                      ),
              ),
            ),
            OmeoListTile(
              icon: OmeoIcons.sparkles,
              iconTone: OmeoTone.neutral,
              title: l.appProfileConsentPhotoTraining,
              subtitle: l.appProfileConsentPhotoTrainingSub,
              showChevron: false,
              trailing: OmeoSwitch(
                value: photoTraining?.granted ?? false,
                semanticLabel: l.appProfileConsentPhotoTraining,
                onChanged: writing || photoTraining?.withdrawable == false
                    ? null
                    : (value) => unawaited(
                        setConsent(ConsentKind.photoTraining, granted: value),
                      ),
              ),
            ),
          ],
        ),
        if (contributions > 0)
          Padding(
            padding: const EdgeInsets.only(top: OmeoTokens.space2),
            child: Text(
              l.appMealDetailContributions(contributions),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// Export des données : dernier export et nouvelle demande.
class _ExportCard extends ConsumerWidget {
  const _ExportCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final requesting = ref.watch(exportRequesterProvider).isLoading;
    final exports = ref.watch(exportsProvider).value ?? const <DataExport>[];
    final latest = exports.isEmpty ? null : exports.first;
    final download = latest?.downloadUrl;

    Future<void> request() async {
      final ok = await ref.read(exportRequesterProvider.notifier).request();
      if (!context.mounted) return;
      showOmeoToast(
        context,
        ok
            ? l.appProfileExportRequested
            : failureMessage(l, ref.read(exportRequesterProvider).error!),
      );
    }

    final status = switch (latest) {
      DataExport(status: DataExportStatusEnum.queued, :final requestedAt) =>
        l.appProfileExportQueued(context.mediumDate(requestedAt.toLocal())),
      DataExport(status: DataExportStatusEnum.ready, :final expiresAt?) =>
        l.appProfileExportReady(context.mediumDate(expiresAt.toLocal())),
      _ => null,
    };

    return OmeoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const BadgeIcon(OmeoIcons.download),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.appProfileExport, style: text.titleSmall),
                    Text(
                      status ?? l.appProfileExportBody,
                      style: text.bodySmall?.copyWith(color: t.text3),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: OmeoTokens.space3),
          if (latest?.status == DataExportStatusEnum.ready && download != null)
            OmeoButton(
              label: l.appProfileExportDownload,
              icon: OmeoIcons.download,
              size: OmeoButtonSize.medium,
              onPressed: () => unawaited(openExternal(Uri.parse(download))),
            )
          else
            OmeoButton(
              label: l.appProfileExportRequest,
              variant: OmeoButtonVariant.outline,
              size: OmeoButtonSize.medium,
              loading: requesting,
              onPressed:
                  requesting || latest?.status == DataExportStatusEnum.queued
                  ? null
                  : () => unawaited(request()),
            ),
        ],
      ),
    );
  }
}

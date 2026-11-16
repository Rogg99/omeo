import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/offline/offline_queue.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/auth/application/session.dart';
import 'package:omeo/features/auth/presentation/entry_screens.dart';
import 'package:omeo/features/profile/application/app_settings.dart';
import 'package:omeo/features/profile/application/profile_controllers.dart';
import 'package:omeo/features/profile/application/unit_preferences.dart';
import 'package:omeo/features/profile/presentation/goal_labels.dart';
import 'package:omeo/features/profile/presentation/profile_widgets.dart';
import 'package:omeo/features/support/data/device_details.dart';
import 'package:omeo/features/tracking/application/tracking_controllers.dart';
import 'package:omeo/features/tracking/data/health.dart';
import 'package:omeo/features/tracking/data/tracking_repository.dart';
import 'package:omeo_api/omeo_api.dart';

/// Store de l'appareil, pour les liens d'abonnement et de notation.
String storeKey() =>
    defaultTargetPlatform == TargetPlatform.iOS ? 'app_store' : 'google_play';

/// Unité lisible (« kg », « ft / in »…).
String unitLabel(AppLocalizations l, String unit) =>
    l.appProfileUnitLabel(unit);

// ───────────────────────────── PRF-06 ─────────────────────────────

typedef SettingsNavigation = ({
  VoidCallback openLanguage,
  VoidCallback openUnits,
  VoidCallback openNotifications,
  VoidCallback openPrivacy,
  VoidCallback openHelp,
  VoidCallback openDeleteAccount,
  VoidCallback rateInStore,
  VoidCallback contactSupport,
});

/// Paramètres (PRF-06) : apparence, langue, unités, notifications,
/// confidentialité, note, déconnexion et suppression.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({required this.navigation, super.key});

  final SettingsNavigation navigation;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// Appuis successifs sur la version (5 ouvrent le panneau de dev).
  int _versionTaps = 0;

  void _onVersionTap() {
    final panel = ref.read(devPanelProvider);
    if (panel == null) return;
    _versionTaps++;
    if (_versionTaps < 5) return;
    _versionTaps = 0;
    unawaited(HapticFeedback.mediumImpact());
    unawaited(
      Navigator.of(context).push(MaterialPageRoute<void>(builder: panel)),
    );
  }

  Future<void> _setTheme(ThemeMode mode) async {
    final l = AppLocalizations.of(context);
    final ok = await ref.read(displayPreferencesProvider).setTheme(mode);
    if (!ok && mounted) {
      showOmeoToast(
        context,
        failureMessage(l, ref.read(profileSaverProvider).error ?? Object()),
      );
    }
  }

  Future<void> _export() async {
    final l = AppLocalizations.of(context);
    final ok = await ref.read(exportRequesterProvider.notifier).request();
    if (!mounted) return;
    showOmeoToast(
      context,
      ok
          ? l.appProfileExportRequested
          : failureMessage(l, ref.read(exportRequesterProvider).error!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final nav = widget.navigation;
    final settings = ref.watch(appSettingsProvider);
    final prefs = ref.watch(meProvider).value?.preferences;
    final languageCode =
        settings.languageCode ?? Localizations.localeOf(context).languageCode;
    final language = appLanguages
        .where((lang) => lang.code == languageCode)
        .firstOrNull;
    final details = ref.watch(deviceDetailsProvider).value;

    return SettingsPage(
      title: l.appProfileSettings,
      children: [
        GroupLabel(l.appProfileDisplay, first: true),
        OmeoCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const BadgeIcon(OmeoIcons.sun, tone: OmeoTone.neutral),
                  const SizedBox(width: 14),
                  Text(
                    l.appProfileAppearance,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
              const SizedBox(height: OmeoTokens.space3),
              OmeoSegmented<ThemeMode>(
                selected: settings.themeMode,
                onChanged: (mode) => unawaited(_setTheme(mode)),
                segments: [
                  (value: ThemeMode.light, label: l.appProfileThemeLight),
                  (value: ThemeMode.dark, label: l.appProfileThemeDark),
                  (value: ThemeMode.system, label: l.appProfileThemeSystem),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: OmeoTokens.space3),
        OmeoList(
          children: [
            OmeoListTile(
              icon: OmeoIcons.languages,
              iconTone: OmeoTone.neutral,
              title: l.appProfileLanguage,
              subtitle: language?.name,
              onTap: nav.openLanguage,
            ),
            OmeoListTile(
              icon: OmeoIcons.ruler,
              iconTone: OmeoTone.neutral,
              title: l.appProfileUnits,
              subtitle: prefs == null
                  ? null
                  : l.appProfileUnitsValue(
                      unitLabel(l, prefs.unitWeight?.value ?? 'kg'),
                      unitLabel(l, prefs.unitHeight?.value ?? 'cm'),
                      unitLabel(l, prefs.unitVolume?.value ?? 'cl'),
                    ),
              onTap: nav.openUnits,
            ),
            OmeoListTile(
              icon: OmeoIcons.bell,
              iconTone: OmeoTone.neutral,
              title: l.appProfileNotifications,
              subtitle: l.appProfileNotificationsSub,
              onTap: nav.openNotifications,
            ),
          ],
        ),
        GroupLabel(l.appProfilePrivacySection),
        OmeoList(
          children: [
            OmeoListTile(
              icon: OmeoIcons.shieldCheck,
              iconTone: OmeoTone.neutral,
              title: l.appProfilePrivacyItem,
              onTap: nav.openPrivacy,
            ),
            OmeoListTile(
              icon: OmeoIcons.download,
              iconTone: OmeoTone.neutral,
              title: l.appProfileExport,
              subtitle: l.appProfileExportSub,
              onTap: ref.watch(exportRequesterProvider).isLoading
                  ? null
                  : () => unawaited(_export()),
            ),
          ],
        ),
        GroupLabel(l.appProfileOmeoSection),
        OmeoList(
          children: [
            OmeoListTile(
              icon: OmeoIcons.star,
              iconTone: OmeoTone.accent,
              title: l.appProfileRate,
              onTap: () => unawaited(
                showRatingSheet(
                  context,
                  onRateInStore: nav.rateInStore,
                  onContact: nav.contactSupport,
                ),
              ),
            ),
            OmeoListTile(
              icon: OmeoIcons.help,
              iconTone: OmeoTone.neutral,
              title: l.appProfileHelp,
              onTap: nav.openHelp,
            ),
          ],
        ),
        const SizedBox(height: OmeoTokens.space4),
        OmeoList(
          children: [
            OmeoListTile(
              icon: OmeoIcons.logout,
              title: l.appProfileLogout,
              danger: true,
              showChevron: false,
              onTap: () => unawaited(showSignOutSheet(context)),
            ),
            OmeoListTile(
              icon: OmeoIcons.trash,
              title: l.appProfileDelete,
              danger: true,
              showChevron: false,
              onTap: nav.openDeleteAccount,
            ),
          ],
        ),
        if (details != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _onVersionTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                l.appProfileVersion(
                  details.appVersion,
                  details.build,
                  details.os,
                ),
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: t.text3),
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────────── PRF-07 ─────────────────────────────

/// Langue (PRF-07) : les 8 langues dans leur propre écriture. L'arabe
/// bascule l'interface de droite à gauche.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final selected =
        ref.watch(appSettingsProvider).languageCode ??
        Localizations.localeOf(context).languageCode;
    return SettingsPage(
      title: l.appProfileLanguage,
      children: [
        LanguageList(
          selected: selected,
          onSelect: (code) async {
            unawaited(HapticFeedback.selectionClick());
            final ok = await ref
                .read(displayPreferencesProvider)
                .setLanguage(code);
            if (!ok && context.mounted) {
              showOmeoToast(
                context,
                failureMessage(
                  AppLocalizations.of(context),
                  ref.read(profileSaverProvider).error ?? Object(),
                ),
              );
            }
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: Text(
            l.appProfileLanguageNote,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: context.omeo.text3),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────────── PRF-08 ─────────────────────────────

/// Unités (PRF-08) : poids, taille et liquides. Les données restent en
/// métrique ; seule la conversion à l'affichage change (D23).
class UnitsScreen extends ConsumerWidget {
  const UnitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final prefs = ref.watch(meProvider).value?.preferences;
    if (prefs == null) {
      return SettingsPage(
        title: l.appProfileUnits,
        children: const [Skeleton(height: 220, radius: OmeoTokens.rLg)],
      );
    }

    Future<void> save(ProfileUpdate update) async {
      unawaited(HapticFeedback.selectionClick());
      final saved = await ref.read(profileSaverProvider.notifier).save(update);
      if (saved == null && context.mounted) {
        showOmeoToast(
          context,
          failureMessage(l, ref.read(profileSaverProvider).error ?? Object()),
        );
      }
    }

    Widget group<T>(
      String label,
      T selected,
      List<(T, String)> options,
      ProfileUpdate Function(T) update,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: OmeoTokens.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GroupLabel(label, first: true),
          OmeoSegmented<T>(
            selected: selected,
            onChanged: (value) => unawaited(save(update(value))),
            segments: [
              for (final (value, unit) in options)
                (value: value, label: unitLabel(l, unit)),
            ],
          ),
        ],
      ),
    );

    return SettingsPage(
      title: l.appProfileUnits,
      children: [
        group<ProfileUpdateUnitWeightEnum>(
          l.appProfileUnitWeight,
          prefs.weightSystem.name == 'metric'
              ? ProfileUpdateUnitWeightEnum.kg
              : ProfileUpdateUnitWeightEnum.lb,
          [
            (ProfileUpdateUnitWeightEnum.kg, 'kg'),
            (ProfileUpdateUnitWeightEnum.lb, 'lb'),
          ],
          (v) => ProfileUpdate(unitWeight: v),
        ),
        group<ProfileUpdateUnitHeightEnum>(
          l.appProfileUnitHeight,
          prefs.heightSystem.name == 'metric'
              ? ProfileUpdateUnitHeightEnum.cm
              : ProfileUpdateUnitHeightEnum.ft,
          [
            (ProfileUpdateUnitHeightEnum.cm, 'cm'),
            (ProfileUpdateUnitHeightEnum.ft, 'ft'),
          ],
          (v) => ProfileUpdate(unitHeight: v),
        ),
        group<ProfileUpdateUnitVolumeEnum>(
          l.appProfileUnitVolume,
          prefs.volumeSystem.name == 'metric'
              ? ProfileUpdateUnitVolumeEnum.cl
              : ProfileUpdateUnitVolumeEnum.oz,
          [
            (ProfileUpdateUnitVolumeEnum.cl, 'cl'),
            (ProfileUpdateUnitVolumeEnum.oz, 'oz'),
          ],
          (v) => ProfileUpdate(unitVolume: v),
        ),
        Text(
          l.appProfileUnitsNote,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.omeo.text3),
        ),
      ],
    );
  }
}

// ───────────────────────────── PRF-05 ─────────────────────────────

/// Connexion santé lue dans la progression de la semaine (renvoyée par
/// l'API avec chaque courbe).
final FutureProvider<HealthConnection?> healthConnectionProvider =
    FutureProvider.autoDispose(
      (ref) async => (await ref.watch(
        progressProvider((
          metric: ProgressMetric.kcal,
          range: ProgressRange.week,
        )).future,
      )).health,
    );

/// Santé & activité (PRF-05) : connexion Health Connect / Apple Health,
/// types lus (jamais d'écriture) et ajustement de l'objectif.
class HealthSettingsScreen extends ConsumerWidget {
  const HealthSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final access = ref.watch(healthAccessProvider);
    final busy = ref.watch(healthProvider).isLoading;
    final adjust =
        ref.watch(meProvider).value?.profile.activityAdjustment ?? false;
    final saving = ref.watch(profileSaverProvider).isLoading;

    Future<void> connect() async {
      final ok = await ref.read(healthProvider.notifier).connect();
      if (!ok && context.mounted && ref.read(healthProvider).hasError) {
        showOmeoToast(
          context,
          failureMessage(l, ref.read(healthProvider).error!),
        );
      }
    }

    Future<void> disconnect(String source) async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(l.appProfileHealthDisconnect(source)),
          content: Text(l.appProfileHealthDisconnectBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(l.commonActionCancel),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: t.danger),
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(l.commonActionConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      await ref.read(healthProvider.notifier).disconnect();
    }

    return SettingsPage(
      title: l.appProfileHealthTitle,
      children: [
        AsyncSection<HealthConnection?>(
          provider: healthConnectionProvider,
          errorTitle: l.appProfileLoadError,
          onRetry: () => ref.invalidate(progressProvider),
          builder: (context, health) {
            final connected = health?.connected ?? false;
            final sourceKey =
                health?.source_?.value ?? access?.source.value ?? '';
            final source = l.appProfileHealthSource(sourceKey);
            final granted = health?.grantedTypes ?? const <String>[];
            if (access == null && !connected) {
              return OmeoBanner(
                icon: OmeoIcons.info,
                child: Text(l.appProfileHealthUnavailable),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OmeoCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const BadgeIcon(OmeoIcons.heart, tone: OmeoTone.info),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(source, style: text.titleSmall),
                            Text(
                              !connected
                                  ? l.appProfileHealthDisconnected
                                  : health?.lastSyncAt == null
                                  ? l.appProfileHealthConnected
                                  : l.appProfileHealthSynced(
                                      context.dateTime(
                                        health!.lastSyncAt!.toLocal(),
                                      ),
                                    ),
                              style: text.bodySmall?.copyWith(color: t.text3),
                            ),
                          ],
                        ),
                      ),
                      if (connected)
                        OmeoTag(
                          l.appProfileHealthActive,
                          icon: OmeoIcons.check,
                        )
                      else
                        OmeoButton(
                          label: l.appProfileHealthConnect,
                          size: OmeoButtonSize.small,
                          expand: false,
                          loading: busy,
                          onPressed: busy ? null : () => unawaited(connect()),
                        ),
                    ],
                  ),
                ),
                if (connected) ...[
                  GroupLabel(l.appProfileHealthRead),
                  OmeoList(
                    children: [
                      for (final type in HealthType.values)
                        OmeoListTile(
                          title: l.appProfileHealthType(type.value),
                          subtitle: granted.contains(type.value)
                              ? l.appProfileHealthAllowed
                              : l.appProfileHealthNotAllowed,
                          showChevron: false,
                          trailing: OmeoIcon(
                            granted.contains(type.value)
                                ? OmeoIcons.check
                                : OmeoIcons.minus,
                            size: 20,
                            color: granted.contains(type.value)
                                ? t.primaryText
                                : t.text3,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: OmeoTokens.space2),
                  Text(
                    '${l.appProfileHealthWrittenNone}\n'
                    '${l.appProfileHealthManageHint}',
                    style: text.bodySmall?.copyWith(color: t.text3),
                  ),
                ],
                GroupLabel(l.appProfileHealthGoal),
                OmeoList(
                  children: [
                    OmeoListTile(
                      icon: OmeoIcons.target,
                      title: l.appProfileActivityAdjust,
                      subtitle: l.appProfileActivityAdjustSub,
                      showChevron: false,
                      trailing: OmeoSwitch(
                        value: adjust,
                        semanticLabel: l.appProfileActivityAdjust,
                        onChanged: saving
                            ? null
                            : (value) => unawaited(
                                ref
                                    .read(profileSaverProvider.notifier)
                                    .save(
                                      ProfileUpdate(activityAdjustment: value),
                                    ),
                              ),
                      ),
                    ),
                  ],
                ),
                if (connected) ...[
                  const SizedBox(height: OmeoTokens.space5),
                  OmeoButton(
                    label: l.appProfileHealthDisconnect(source),
                    variant: OmeoButtonVariant.dangerSoft,
                    size: OmeoButtonSize.medium,
                    loading: busy,
                    onPressed: busy
                        ? null
                        : () => unawaited(disconnect(source)),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

// ───────────────────────────── PRF-10 ─────────────────────────────

/// Se déconnecter (PRF-10) : de cet appareil ou de tous. Les saisies en
/// attente sont envoyées d'abord.
Future<void> showSignOutSheet(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showOmeoSheet<void>(
    context: context,
    title: l.appProfileLogoutTitle,
    closeLabel: l.commonActionClose,
    builder: (_) => const SignOutSheet(),
  );
}

class SignOutSheet extends ConsumerWidget {
  const SignOutSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(signOutProvider).isLoading;
    final pending = ref.watch(pendingWritesProvider).value?.length ?? 0;

    Future<void> signOut({required bool allDevices}) async {
      final outcome = await ref
          .read(signOutProvider.notifier)
          .signOut(allDevices: allDevices);
      if (!context.mounted) return;
      if (outcome == SignOutOutcome.pendingWrites) {
        showOmeoToast(context, l.appProfileLogoutPendingFailed);
        return;
      }
      Navigator.of(context).pop();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pending > 0) ...[
          OmeoBanner(
            icon: OmeoIcons.cloudUp,
            tone: OmeoTone.warning,
            child: Text(l.appProfileLogoutPending(pending)),
          ),
          const SizedBox(height: OmeoTokens.space3),
        ],
        OmeoButton(
          label: l.appProfileLogoutThis,
          loading: busy,
          onPressed: busy ? null : () => unawaited(signOut(allDevices: false)),
        ),
        const SizedBox(height: 10),
        OmeoButton(
          label: l.appProfileLogoutAll,
          variant: OmeoButtonVariant.outline,
          onPressed: busy ? null : () => unawaited(signOut(allDevices: true)),
        ),
        const SizedBox(height: 10),
        OmeoButton(
          label: l.commonActionCancel,
          variant: OmeoButtonVariant.ghost,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

// ───────────────────────────── PRF-13 ─────────────────────────────

/// Noter Omeo (PRF-13) : une bonne note mène au store, une note basse au
/// support.
Future<void> showRatingSheet(
  BuildContext context, {
  required VoidCallback onRateInStore,
  required VoidCallback onContact,
}) => showOmeoSheet<void>(
  context: context,
  builder: (_) =>
      RatingSheet(onRateInStore: onRateInStore, onContact: onContact),
);

class RatingSheet extends StatefulWidget {
  const RatingSheet({
    required this.onRateInStore,
    required this.onContact,
    super.key,
  });

  final VoidCallback onRateInStore;
  final VoidCallback onContact;

  @override
  State<RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<RatingSheet> {
  /// Note choisie (1 à 5), 0 tant que rien n'est choisi.
  int _stars = 0;

  static const _goodRating = 4;

  void _close(VoidCallback then) {
    Navigator.of(context).pop();
    then();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final store = l.appProfileStoreName(storeKey());
    return Column(
      children: [
        const SizedBox(height: OmeoTokens.space2),
        const BadgeIcon(
          OmeoIcons.star,
          tone: OmeoTone.accent,
          size: BadgeSize.large,
          round: true,
        ),
        const SizedBox(height: OmeoTokens.space4),
        Semantics(
          header: true,
          child: Text(l.appProfileRateTitle, style: text.headlineSmall),
        ),
        const SizedBox(height: OmeoTokens.space2),
        Text(
          l.appProfileRateBody,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: t.text2),
        ),
        const SizedBox(height: OmeoTokens.space5),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 1; i <= 5; i++)
              Semantics(
                button: true,
                selected: i <= _stars,
                label: l.appProfileRateStar(i),
                excludeSemantics: true,
                child: IconButton(
                  iconSize: 36,
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  onPressed: () {
                    unawaited(HapticFeedback.selectionClick());
                    setState(() => _stars = i);
                  },
                  icon: Icon(
                    i <= _stars
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: t.accent,
                  ),
                ),
              ),
          ],
        ),
        if (_stars > 0 && _stars < _goodRating) ...[
          const SizedBox(height: OmeoTokens.space3),
          Text(
            l.appProfileRateLowBody,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: t.text2),
          ),
        ],
        const SizedBox(height: OmeoTokens.space5),
        if (_stars > 0 && _stars < _goodRating)
          OmeoButton(
            label: l.appProfileRateContact,
            icon: OmeoIcons.message,
            onPressed: () => _close(widget.onContact),
          )
        else
          OmeoButton(
            label: l.appProfileRateStore(store),
            onPressed: _stars == 0 ? null : () => _close(widget.onRateInStore),
          ),
        const SizedBox(height: 4),
        OmeoButton(
          label: l.appProfileRateLater,
          variant: OmeoButtonVariant.ghost,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

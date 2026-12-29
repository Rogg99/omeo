import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/auth/application/session.dart';
import 'package:omeo/features/meals/application/quotas_controller.dart';
import 'package:omeo/features/meals/data/photo_compressor.dart';
import 'package:omeo/features/profile/application/profile_controllers.dart';
import 'package:omeo/features/profile/application/unit_preferences.dart';
import 'package:omeo/features/profile/data/photo_picker.dart';
import 'package:omeo/features/profile/presentation/goal_labels.dart';
import 'package:omeo/features/profile/presentation/profile_widgets.dart';
import 'package:omeo/features/profile/presentation/unit_format.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/theme/tokens.g.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// Destinations ouvertes depuis le profil, branchées par le routeur.
typedef ProfileNavigation = ({
  VoidCallback openSettings,
  VoidCallback editBody,
  VoidCallback openAccount,
  VoidCallback openHealth,
  VoidCallback openHelp,
  VoidCallback? openSubscription,
  VoidCallback? discoverPlus,
  VoidCallback? openReferral,
  VoidCallback? openRewards,
});

/// Profil (PRF-01) : identité, offre et quotas, corps et objectif,
/// parrainage, raccourcis.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({required this.navigation, super.key});

  final ProfileNavigation navigation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final me = ref.watch(meProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref
              ..invalidate(quotasProvider)
              ..invalidate(meProvider);
            await ref.read(meProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.only(bottom: 120),
            children: [
              OmeoTopBar(
                title: l.appProfileTitle,
                backLabel: l.commonActionBack,
                trailing: OmeoIconButton(
                  icon: OmeoIcons.settings,
                  semanticLabel: l.appProfileSettings,
                  onPressed: navigation.openSettings,
                ),
              ),
              switch (me) {
                AsyncValue(:final value?) => _ProfileContent(
                  me: value,
                  navigation: navigation,
                ),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appProfileLoadError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(meProvider),
                ),
                _ => const _ProfileSkeleton(),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.me, required this.navigation});

  final Me me;
  final ProfileNavigation navigation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final t = context.omeo;
    final rewards = me.rewardsSummary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AvatarHeader(me: me),
        const SizedBox(height: OmeoTokens.space3),
        Text(
          '${me.profile.firstName} ${me.profile.lastName}',
          textAlign: TextAlign.center,
          style: text.headlineMedium,
        ),
        Text(
          me.email,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: t.text2),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PlanCard(
                entitlements: me.entitlements,
                onDiscoverPlus: navigation.discoverPlus,
                onManage: navigation.openSubscription,
              ),
              SectionTitle(
                l.appProfileBodyTitle,
                actionLabel: l.appProfileEdit,
                onAction: navigation.editBody,
              ),
              _BodyCard(me: me),
              if (navigation.openReferral != null) ...[
                const SizedBox(height: OmeoTokens.space3),
                OmeoCard(
                  variant: OmeoCardVariant.accent,
                  padding: const EdgeInsets.all(16),
                  onTap: navigation.openReferral,
                  child: Row(
                    children: [
                      BadgeIcon(
                        OmeoIcons.gift,
                        tone: OmeoTone.accent,
                        background: t.surface,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.appProfileReferralTitle,
                              style: text.titleSmall,
                            ),
                            Text(
                              l.appProfileReferralSub,
                              style: text.bodySmall?.copyWith(color: t.text2),
                            ),
                          ],
                        ),
                      ),
                      OmeoIcon(
                        OmeoIcons.chevR,
                        size: 20,
                        color: t.text3,
                        mirrorInRtl: true,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: OmeoTokens.space3),
              OmeoList(
                children: [
                  if (rewards != null)
                    OmeoListTile(
                      icon: OmeoIcons.award,
                      iconTone: OmeoTone.accent,
                      title: l.appProfileRewards,
                      subtitle: l.appProfileRewardsSub(
                        rewards.level.rank,
                        rewards.streak,
                      ),
                      onTap: navigation.openRewards,
                      showChevron: navigation.openRewards != null,
                    ),
                  OmeoListTile(
                    icon: OmeoIcons.heart,
                    title: l.appProfileHealth,
                    subtitle: l.appProfileHealthSub,
                    onTap: navigation.openHealth,
                  ),
                  OmeoListTile(
                    icon: OmeoIcons.user,
                    iconTone: OmeoTone.neutral,
                    title: l.appProfileAccount,
                    subtitle: l.appProfileAccountSub,
                    onTap: navigation.openAccount,
                  ),
                  OmeoListTile(
                    icon: OmeoIcons.help,
                    iconTone: OmeoTone.neutral,
                    title: l.appProfileHelp,
                    subtitle: l.appProfileHelpSub,
                    onTap: navigation.openHelp,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Photo de profil avec son bouton de changement (appareil photo ou
/// galerie).
class _AvatarHeader extends ConsumerWidget {
  const _AvatarHeader({required this.me});

  final Me me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(avatarProvider).isLoading;

    Future<void> change() async {
      final origin = await showOmeoSheet<PhotoOrigin>(
        context: context,
        title: l.appProfileChangePhoto,
        closeLabel: l.commonActionClose,
        builder: (sheet) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OmeoButton(
              label: l.appMealCameraShutter,
              icon: OmeoIcons.camera,
              onPressed: () => Navigator.of(sheet).pop(PhotoOrigin.camera),
            ),
            const SizedBox(height: OmeoTokens.space2),
            OmeoButton(
              label: l.appMealCameraGallery,
              icon: OmeoIcons.image,
              variant: OmeoButtonVariant.outline,
              onPressed: () => Navigator.of(sheet).pop(PhotoOrigin.gallery),
            ),
          ],
        ),
      );
      if (origin == null) return;
      final changed = await ref.read(avatarProvider.notifier).change(origin);
      if (!context.mounted) return;
      final error = ref.read(avatarProvider).error;
      if (changed) {
        showOmeoToast(context, l.appProfilePhotoUpdated, icon: OmeoIcons.check);
      } else if (error != null) {
        showOmeoToast(
          context,
          error is UnreadablePhotoException
              ? l.appProfilePhotoUnreadable
              : failureMessage(l, error),
        );
      }
    }

    return Center(
      child: SizedBox(
        width: 104,
        height: 100,
        child: Stack(
          children: [
            ProfileAvatar(profile: me.profile),
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: busy
                  ? const OmeoSpinner(size: 34)
                  : OmeoIconButton(
                      icon: OmeoIcons.camera,
                      small: true,
                      semanticLabel: l.appProfileChangePhoto,
                      onPressed: () => unawaited(change()),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte de l'offre (`.card.black`) : essai, Free ou Plus, et quotas tels
/// que renvoyés par l'API.
class _PlanCard extends ConsumerWidget {
  const _PlanCard({
    required this.entitlements,
    required this.onDiscoverPlus,
    required this.onManage,
  });

  final Entitlements entitlements;
  final VoidCallback? onDiscoverPlus;
  final VoidCallback? onManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final onCard = context.omeo.onContrast;
    final text = Theme.of(context).textTheme;
    final quotas = ref.watch(quotasProvider).value ?? const <Quota>[];
    final tier = entitlements.tier;
    final until = switch (tier) {
      PlanTier.trial => entitlements.trialEndsAt,
      PlanTier.plus => entitlements.plusUntil,
      PlanTier.free => null,
    };
    final muted = text.bodySmall?.copyWith(
      color: onCard.withValues(alpha: 0.7),
    );

    Widget quota(String label, QuotaFeatureEnum feature) {
      final q = quotas.where((q) => q.feature == feature).firstOrNull;
      final limit = q?.limit;
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: muted),
            Text(
              q == null
                  ? '—'
                  : limit == null
                  ? l.appProfileQuotaUnlimited
                  : l.appProfileQuotaValue(q.used, limit),
              style: text.titleMedium?.copyWith(color: onCard),
            ),
          ],
        ),
      );
    }

    return OmeoCard(
      variant: OmeoCardVariant.black,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              OmeoTag(
                switch (tier) {
                  PlanTier.trial => l.appProfilePlanTrial,
                  PlanTier.free => l.appProfilePlanFree,
                  PlanTier.plus => l.appProfilePlanPlus,
                },
                tone: OmeoTone.glass,
                icon: OmeoIcons.crown,
              ),
              const Spacer(),
              if (until != null)
                Flexible(
                  child: Text(
                    l.appProfilePlanUntil(context.mediumDate(until.toLocal())),
                    style: muted,
                    textAlign: TextAlign.end,
                  ),
                ),
            ],
          ),
          const SizedBox(height: OmeoTokens.space4),
          Row(
            children: [
              quota(l.appProfileQuotaPhoto, QuotaFeatureEnum.photoAnalysis),
              const SizedBox(width: OmeoTokens.space4),
              quota(l.appProfileQuotaText, QuotaFeatureEnum.textAnalysis),
            ],
          ),
          const SizedBox(height: OmeoTokens.space4),
          if (tier == PlanTier.plus)
            OmeoButton(
              label: l.appProfileManagePlan,
              variant: OmeoButtonVariant.white,
              size: OmeoButtonSize.medium,
              onPressed: onManage,
            )
          else
            OmeoButton(
              label: l.commonPlusDiscover,
              variant: OmeoButtonVariant.white,
              size: OmeoButtonSize.medium,
              onPressed: onDiscoverPlus,
            ),
        ],
      ),
    );
  }
}

/// Mesures et objectifs, dans les unités de l'utilisateur (D23).
class _BodyCard extends StatelessWidget {
  const _BodyCard({required this.me});

  final Me me;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = me.profile;
    final prefs = me.preferences;
    final goals = p.goals;
    final items = [
      (OmeoIcons.pin, l.appProfileFieldCity, p.cityLabel ?? p.city?.name),
      (
        OmeoIcons.user,
        l.appProfileFieldAge,
        p.age == null ? null : l.appProfileAgeValue(p.age!),
      ),
      (
        OmeoIcons.ruler,
        l.appProfileFieldHeight,
        context.height(p.heightCm, prefs.heightSystem),
      ),
      (
        OmeoIcons.scale,
        l.appProfileFieldWeight,
        context.weight(p.currentWeightKg, prefs.weightSystem),
      ),
      (
        OmeoIcons.flag,
        l.appProfileFieldTarget,
        context.weight(p.targetWeightKg, prefs.weightSystem),
      ),
      (
        OmeoIcons.target,
        l.appProfileFieldGoals,
        goals.isEmpty
            ? null
            : goals.length == 1
            ? goalLabel(l, goals.first)
            : l.appProfileGoalsMore(
                goalLabel(l, goals.first),
                goals.length - 1,
              ),
      ),
    ];
    return OmeoCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 16,
            children: [
              for (final (icon, label, value) in items)
                SizedBox(
                  width: width,
                  child: _BodyFact(icon: icon, label: label, value: value),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BodyFact extends StatelessWidget {
  const _BodyFact({
    required this.icon,
    required this.label,
    required this.value,
  });

  final OmeoIcons icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              OmeoIcon(icon, size: 14, color: t.text3),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: text.bodySmall?.copyWith(color: t.text3),
                ),
              ),
            ],
          ),
          Text(value ?? '—', style: text.titleSmall),
        ],
      ),
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Skeleton(width: 96, height: 96, radius: 48),
          SizedBox(height: 12),
          Skeleton(width: 180, height: 24),
          SizedBox(height: 20),
          Skeleton(height: 170, radius: OmeoTokens.rLg),
          SizedBox(height: 28),
          Skeleton(height: 150, radius: OmeoTokens.rLg),
        ],
      ),
    );
  }
}

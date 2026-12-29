import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/notifications/application/notifications_controllers.dart';
import 'package:omeo/features/profile/presentation/goal_labels.dart';
import 'package:omeo/features/profile/presentation/profile_widgets.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/theme/tokens.g.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// « 07:30 » vers une heure du sélecteur.
TimeOfDay? _parse(String? hhmm) {
  final parts = hhmm?.split(':');
  if (parts == null || parts.length != 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  return h == null || m == null ? null : TimeOfDay(hour: h, minute: m);
}

/// Heure du sélecteur vers le format de l'API (« 07:30 »).
String _format(TimeOfDay t) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(t.hour)}:${two(t.minute)}';
}

/// Réglages des notifications (NOT-03) : par catégorie, heures de rappel,
/// jour de pesée, heures calmes. L'abonnement n'est pas désactivable.
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SettingsPage(
      title: l.appNotificationsTitle,
      eyebrow: l.appNotificationsSettingsEyebrow,
      children: [
        AsyncSection<NotificationPreferences>(
          provider: notificationPreferencesProvider,
          errorTitle: l.appNotificationsLoadError,
          onRetry: () => ref.invalidate(notificationPreferencesProvider),
          skeletonHeight: 480,
          builder: (context, prefs) => _Settings(prefs: prefs),
        ),
      ],
    );
  }
}

class _Settings extends ConsumerWidget {
  const _Settings({required this.prefs});

  final NotificationPreferences prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final controller = ref.read(notificationPreferencesProvider.notifier);
    final c = prefs.categories;
    final times = prefs.mealReminderTimes;

    Future<void> run(Future<bool> Function() save) async {
      unawaited(HapticFeedback.selectionClick());
      final ok = await save();
      if (!ok && context.mounted) {
        showOmeoToast(
          context,
          failureMessage(l, controller.lastError ?? Object()),
        );
      }
    }

    Widget toggle(
      NotificationCategory category,
      OmeoIcons icon,
      OmeoTone tone,
      String title, {
      String? subtitle,
      VoidCallback? onTap,
    }) => OmeoListTile(
      icon: icon,
      iconTone: tone,
      title: title,
      subtitle: subtitle,
      showChevron: false,
      onTap: onTap,
      trailing: OmeoSwitch(
        value: c.isOn(category),
        semanticLabel: title,
        onChanged: (on) =>
            unawaited(run(() => controller.toggle(category, on: on))),
      ),
    );

    final mealTimes = [
      times?.breakfast,
      times?.lunch,
      times?.dinner,
    ].whereType<String>().join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OmeoList(
          children: [
            toggle(
              NotificationCategory.mealReminders,
              OmeoIcons.utensils,
              OmeoTone.primary,
              l.appNotificationsCatMealReminders,
              subtitle: mealTimes.isEmpty ? null : mealTimes,
              onTap: () => unawaited(
                _editMealTimes(context, prefs, (meal, time) {
                  unawaited(run(() => controller.setMealTime(meal, time)));
                }),
              ),
            ),
            toggle(
              NotificationCategory.hydration,
              OmeoIcons.drop,
              OmeoTone.info,
              l.appNotificationsCatHydration,
              subtitle: l.appNotificationsCatHydrationSub,
            ),
            toggle(
              NotificationCategory.weighIn,
              OmeoIcons.scale,
              OmeoTone.neutral,
              l.appNotificationsCatWeighIn,
              subtitle: prefs.weighInWeekday == null
                  ? null
                  : l.appNotificationsWeighInDay(
                      context.weekdayName(prefs.weighInWeekday!),
                    ),
              onTap: () => unawaited(
                _editWeighInDay(context, prefs.weighInWeekday, (day) {
                  unawaited(run(() => controller.setWeighInDay(day)));
                }),
              ),
            ),
            toggle(
              NotificationCategory.programsChallenges,
              OmeoIcons.flag,
              OmeoTone.primary,
              l.appNotificationsCatPrograms,
            ),
            toggle(
              NotificationCategory.rewards,
              OmeoIcons.award,
              OmeoTone.accent,
              l.appNotificationsCatRewards,
              subtitle: l.appNotificationsCatRewardsSub,
            ),
            toggle(
              NotificationCategory.prevention,
              OmeoIcons.shield,
              OmeoTone.warning,
              l.appNotificationsCatPrevention,
              subtitle: l.appNotificationsCatPreventionSub,
            ),
            toggle(
              NotificationCategory.campaigns,
              OmeoIcons.megaphone,
              OmeoTone.neutral,
              l.appNotificationsCatCampaigns,
              subtitle: l.appNotificationsCatCampaignsSub,
            ),
            toggle(
              NotificationCategory.appTips,
              OmeoIcons.lightbulb,
              OmeoTone.primary,
              l.appNotificationsCatAppTips,
              subtitle: l.appNotificationsCatAppTipsSub,
            ),
            toggle(
              NotificationCategory.religiousGreetings,
              OmeoIcons.sparkles,
              OmeoTone.accent,
              l.appNotificationsCatReligious,
              subtitle: l.appNotificationsCatReligiousSub,
            ),
            OmeoListTile(
              icon: OmeoIcons.crown,
              iconTone: OmeoTone.neutral,
              title: l.appNotificationsCatSubscription,
              subtitle: l.appNotificationsCatSubscriptionSub,
              showChevron: false,
              trailing: Semantics(
                label: l.appNotificationsLocked,
                child: const OmeoTag(
                  '',
                  tone: OmeoTone.neutral,
                  icon: OmeoIcons.lock,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: OmeoTokens.space4),
        OmeoList(
          children: [
            OmeoListTile(
              icon: OmeoIcons.moon,
              title: l.appNotificationsQuietHours,
              subtitle: l.appNotificationsQuietValue(
                prefs.quietStart,
                prefs.quietEnd,
              ),
              onTap: () => unawaited(
                _editQuietHours(context, prefs, ({start, end}) {
                  unawaited(
                    run(
                      () => controller.setQuietHours(start: start, end: end),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: OmeoTokens.space3),
        Text(
          l.appNotificationsFooter,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: t.text3),
        ),
      ],
    );
  }

  Future<void> _editMealTimes(
    BuildContext context,
    NotificationPreferences prefs,
    void Function(MealType meal, String time) onPicked,
  ) async {
    final l = AppLocalizations.of(context);
    final times = prefs.mealReminderTimes;
    final meal = await showOmeoSheet<MealType>(
      context: context,
      title: l.appNotificationsCatMealReminders,
      closeLabel: l.commonActionClose,
      builder: (sheet) => OmeoList(
        children: [
          for (final (type, value) in [
            (MealType.breakfast, times?.breakfast),
            (MealType.lunch, times?.lunch),
            (MealType.dinner, times?.dinner),
          ])
            OmeoListTile(
              icon: OmeoIcons.clock,
              title: l.appMealTypeName(type.value),
              subtitle: value,
              onTap: () => Navigator.of(sheet).pop(type),
            ),
        ],
      ),
    );
    if (meal == null || !context.mounted) return;
    final current = switch (meal) {
      MealType.breakfast => times?.breakfast,
      MealType.lunch => times?.lunch,
      _ => times?.dinner,
    };
    final picked = await showTimePicker(
      context: context,
      helpText: l.appNotificationsReminderTime(l.appMealTypeName(meal.value)),
      initialTime: _parse(current) ?? const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked != null) onPicked(meal, _format(picked));
  }

  Future<void> _editWeighInDay(
    BuildContext context,
    int? current,
    ValueChanged<int> onPicked,
  ) async {
    final l = AppLocalizations.of(context);
    final day = await showOmeoSheet<int>(
      context: context,
      title: l.appNotificationsWeighInTitle,
      closeLabel: l.commonActionClose,
      builder: (sheet) => OmeoList(
        children: [
          for (var d = 1; d <= 7; d++)
            Semantics(
              selected: d == current,
              inMutuallyExclusiveGroup: true,
              child: OmeoListTile(
                title: sheet.weekdayName(d),
                showChevron: false,
                trailing: SelectionMark(selected: d == current, square: false),
                onTap: () => Navigator.of(sheet).pop(d),
              ),
            ),
        ],
      ),
    );
    if (day != null) onPicked(day);
  }

  Future<void> _editQuietHours(
    BuildContext context,
    NotificationPreferences prefs,
    void Function({String? start, String? end}) onPicked,
  ) async {
    final l = AppLocalizations.of(context);
    final start = await showTimePicker(
      context: context,
      helpText: l.appNotificationsQuietStart,
      initialTime:
          _parse(prefs.quietStart) ?? const TimeOfDay(hour: 22, minute: 0),
    );
    if (start == null || !context.mounted) return;
    final end = await showTimePicker(
      context: context,
      helpText: l.appNotificationsQuietEnd,
      initialTime:
          _parse(prefs.quietEnd) ?? const TimeOfDay(hour: 7, minute: 0),
    );
    if (end == null) return;
    onPicked(start: _format(start), end: _format(end));
  }
}

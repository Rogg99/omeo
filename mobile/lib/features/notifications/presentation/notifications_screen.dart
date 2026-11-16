import 'dart:async';

import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/notifications/application/notifications_controllers.dart';
import 'package:omeo/features/profile/presentation/goal_labels.dart';
import 'package:omeo_api/omeo_api.dart' show Notification;

/// Pastille d'une notification selon sa catégorie.
(OmeoIcons, OmeoTone) notificationBadge(String category) => switch (category) {
  final c when c.startsWith('meal') => (OmeoIcons.utensils, OmeoTone.primary),
  final c when c.startsWith('hydration') => (OmeoIcons.drop, OmeoTone.info),
  final c when c.startsWith('weigh') => (OmeoIcons.scale, OmeoTone.neutral),
  final c when c.startsWith('program') || c.startsWith('challenge') => (
    OmeoIcons.flag,
    OmeoTone.primary,
  ),
  final c when c.startsWith('reward') => (OmeoIcons.award, OmeoTone.accent),
  final c when c.startsWith('prevention') => (OmeoIcons.salt, OmeoTone.warning),
  final c when c.startsWith('subscription') => (
    OmeoIcons.crown,
    OmeoTone.neutral,
  ),
  final c when c.startsWith('support') => (OmeoIcons.message, OmeoTone.primary),
  final c when c.startsWith('campaign') => (
    OmeoIcons.megaphone,
    OmeoTone.neutral,
  ),
  _ => (OmeoIcons.bell, OmeoTone.neutral),
};

/// Centre de notifications (NOT-01) et état vide (NOT-02) : non lues
/// marquées, groupées par jour ; chaque notification mène à son écran.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({
    required this.onOpenSettings,
    required this.onOpen,
    super.key,
  });

  final VoidCallback onOpenSettings;

  /// Ouvre le lien profond d'une notification.
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final feed = ref.watch(notificationsProvider);
    final filter = ref.watch(notificationFilterProvider);
    final unread = feed.value?.unreadCount ?? 0;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appNotificationsTitle,
              backLabel: l.commonActionBack,
              trailing: OmeoIconButton(
                icon: OmeoIcons.settings,
                semanticLabel: l.appNotificationsSettings,
                onPressed: onOpenSettings,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OmeoChip(
                          label: l.appNotificationsFilterAll,
                          selected: filter == NotificationFilter.all,
                          onTap: () =>
                              ref
                                      .read(notificationFilterProvider.notifier)
                                      .filter =
                                  NotificationFilter.all,
                        ),
                        OmeoChip(
                          label: l.appNotificationsFilterUnread(unread),
                          selected: filter == NotificationFilter.unread,
                          onTap: () =>
                              ref
                                      .read(notificationFilterProvider.notifier)
                                      .filter =
                                  NotificationFilter.unread,
                        ),
                      ],
                    ),
                  ),
                  if (unread > 0)
                    TextButton(
                      onPressed: () => unawaited(
                        ref.read(notificationsProvider.notifier).markAllRead(),
                      ),
                      child: Text(l.appNotificationsMarkAll),
                    ),
                ],
              ),
            ),
            Expanded(
              child: switch (feed) {
                AsyncValue(:final value?) when value.items.isEmpty => _Empty(
                  unreadOnly: filter == NotificationFilter.unread,
                  onOpenSettings: onOpenSettings,
                ),
                AsyncValue(:final value?) => _Feed(
                  feed: value,
                  onOpen: (n) {
                    unawaited(
                      ref.read(notificationsProvider.notifier).markOpened(n),
                    );
                    final link = n.deeplink;
                    if (link != null) onOpen(link);
                  },
                ),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appNotificationsLoadError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(notificationsProvider),
                ),
                _ => const Padding(
                  padding: EdgeInsets.all(20),
                  child: Skeleton(height: 280, radius: OmeoTokens.rLg),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Jour d'affichage d'une notification (sans l'heure).
DateTime _day(DateTime d) => DateUtils.dateOnly(d.toLocal());

class _Feed extends ConsumerWidget {
  const _Feed({required this.feed, required this.onOpen});

  final NotificationFeed feed;
  final ValueChanged<Notification> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final yesterday = DateUtils.addDaysToDate(today, -1);
    final groups = <DateTime, List<Notification>>{};
    for (final n in feed.items) {
      (groups[_day(n.createdAt)] ??= []).add(n);
    }
    String heading(DateTime day) => day == today
        ? l.appNotificationsToday
        : day == yesterday
        ? l.appNotificationsYesterday
        : context.mediumDate(day);

    final entries = groups.entries.toList();
    return NotificationListener<ScrollNotification>(
      onNotification: (scroll) {
        if (scroll.metrics.extentAfter < 400) {
          unawaited(ref.read(notificationsProvider.notifier).loadMore());
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(notificationsProvider);
          await ref.read(notificationsProvider.future);
        },
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          itemCount: entries.length + (feed.hasMore ? 1 : 0),
          itemBuilder: (context, i) {
            if (i == entries.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: OmeoSpinner(size: 28)),
              );
            }
            final MapEntry(key: day, value: items) = entries[i];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 12 : 20, bottom: 8),
                  child: Semantics(
                    header: true,
                    child: Eyebrow(heading(day)),
                  ),
                ),
                OmeoList(
                  children: [
                    for (final n in items)
                      _NotificationTile(
                        notification: n,
                        onTap: () => onOpen(n),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final Notification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final n = notification;
    final (icon, tone) = notificationBadge(n.category);
    final time = context.time(n.createdAt.toLocal());
    return Semantics(
      button: true,
      label: [
        if (!n.read) l.appNotificationsUnread,
        n.title,
        n.body,
        time,
      ].join('. '),
      excludeSemantics: true,
      child: Material(
        color: n.read
            ? Colors.transparent
            : Color.lerp(t.surface, t.primarySoft, 0.4),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BadgeIcon(icon, tone: tone),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(n.title, style: text.titleSmall),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            time,
                            style: text.bodySmall?.copyWith(color: t.text3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        n.body,
                        style: text.bodySmall?.copyWith(color: t.text2),
                      ),
                    ],
                  ),
                ),
                if (!n.read) ...[
                  const SizedBox(width: 10),
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      color: t.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// État vide calme (NOT-02), avec un lien vers les réglages.
class _Empty extends StatelessWidget {
  const _Empty({required this.unreadOnly, required this.onOpenSettings});

  final bool unreadOnly;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 96, 32, 120),
      children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.surface2,
              shape: BoxShape.circle,
            ),
            child: OmeoIcon(OmeoIcons.bell, size: 40, color: t.text2),
          ),
        ),
        const SizedBox(height: OmeoTokens.space5),
        Semantics(
          header: true,
          child: Text(
            unreadOnly
                ? l.appNotificationsEmptyUnread
                : l.appNotificationsEmptyTitle,
            textAlign: TextAlign.center,
            style: text.headlineSmall,
          ),
        ),
        if (!unreadOnly) ...[
          const SizedBox(height: OmeoTokens.space2),
          Text(
            l.appNotificationsEmptyBody,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: t.text2),
          ),
        ],
        const SizedBox(height: OmeoTokens.space4),
        Center(
          child: TextButton(
            onPressed: onOpenSettings,
            child: Text(l.appNotificationsEmptyAction),
          ),
        ),
      ],
    );
  }
}

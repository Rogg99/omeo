import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/features/notifications/data/notifications_repository.dart';
import 'package:omeo/features/profile/data/profile_repository.dart';
import 'package:omeo_api/omeo_api.dart';

NotificationsRepository _repo(Ref ref) =>
    ref.read(notificationsRepositoryProvider);

// ───────────────────────────── Centre (NOT-01, NOT-02) ─────────────────────

/// Filtre du centre : toutes ou seulement les non lues.
enum NotificationFilter { all, unread }

class NotificationFilterController extends Notifier<NotificationFilter> {
  @override
  NotificationFilter build() => NotificationFilter.all;

  // Le filtre est un état simple : un setter suffit.
  // ignore: avoid_setters_without_getters
  set filter(NotificationFilter value) => state = value;
}

final NotifierProvider<NotificationFilterController, NotificationFilter>
notificationFilterProvider = NotifierProvider(
  NotificationFilterController.new,
);

/// Notifications chargées, page par page.
@immutable
final class NotificationFeed {
  const NotificationFeed({
    required this.items,
    required this.unreadCount,
    this.nextCursor,
    this.loadingMore = false,
  });

  final List<Notification> items;

  /// Nombre de non lues, renvoyé par l'API.
  final int unreadCount;
  final String? nextCursor;
  final bool loadingMore;

  bool get hasMore => nextCursor != null;

  NotificationFeed copyWith({
    List<Notification>? items,
    int? unreadCount,
    String? Function()? nextCursor,
    bool? loadingMore,
  }) => NotificationFeed(
    items: items ?? this.items,
    unreadCount: unreadCount ?? this.unreadCount,
    nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

/// Copie d'une notification marquée comme lue.
Notification _asRead(Notification n) => Notification(
  id: n.id,
  category: n.category,
  title: n.title,
  body: n.body,
  deeplink: n.deeplink,
  image: n.image,
  createdAt: n.createdAt,
  read: true,
);

class NotificationsController extends AsyncNotifier<NotificationFeed> {
  bool get _unreadOnly =>
      ref.read(notificationFilterProvider) == NotificationFilter.unread;

  @override
  Future<NotificationFeed> build() async {
    final filter = ref.watch(notificationFilterProvider);
    final page = await _repo(
      ref,
    ).list(unread: filter == NotificationFilter.unread);
    return NotificationFeed(
      items: page.results,
      unreadCount: page.unreadCount,
      nextCursor: page.nextCursor,
    );
  }

  /// Page suivante (liste paresseuse).
  Future<void> loadMore() async {
    final feed = state.value;
    if (feed == null || !feed.hasMore || feed.loadingMore) return;
    state = AsyncData(feed.copyWith(loadingMore: true));
    try {
      final page = await _repo(
        ref,
      ).list(unread: _unreadOnly, cursor: feed.nextCursor);
      state = AsyncData(
        feed.copyWith(
          items: [...feed.items, ...page.results],
          unreadCount: page.unreadCount,
          nextCursor: () => page.nextCursor,
          loadingMore: false,
        ),
      );
    } on Object {
      // La page déjà affichée reste ; l'utilisateur peut réessayer.
      state = AsyncData(feed.copyWith(loadingMore: false));
    }
  }

  /// Ouverture d'une notification : elle passe en lue.
  Future<void> markOpened(Notification n) async {
    if (n.read) return;
    final unread = await _repo(ref).markRead(ids: [n.id]);
    _apply(unread, (item) => item.id == n.id);
  }

  Future<void> markAllRead() async {
    final unread = await _repo(ref).markRead(all: true);
    _apply(unread, (_) => true);
  }

  void _apply(int unread, bool Function(Notification) read) {
    final feed = state.value;
    ref.invalidate(unreadNotificationsProvider);
    if (feed == null) return;
    state = AsyncData(
      feed.copyWith(
        unreadCount: unread,
        items: [
          for (final item in feed.items)
            if (read(item)) ...[
              if (!_unreadOnly) _asRead(item),
            ] else
              item,
        ],
      ),
    );
  }
}

final AsyncNotifierProvider<NotificationsController, NotificationFeed>
notificationsProvider = AsyncNotifierProvider(NotificationsController.new);

/// Nombre de non lues pour la cloche de l'accueil (renvoyé par l'API).
final FutureProvider<int> unreadNotificationsProvider = FutureProvider(
  (ref) async =>
      (await ref
              .watch(notificationsRepositoryProvider)
              .list(unread: true, limit: 1))
          .unreadCount,
);

// ───────────────────────────── Réglages (NOT-03) ─────────────────────────

/// Catégories réglables par l'utilisateur.
enum NotificationCategory {
  mealReminders,
  hydration,
  weighIn,
  programsChallenges,
  rewards,
  prevention,
  campaigns,
  appTips,
  religiousGreetings,
}

extension NotificationCategoriesRead on NotificationPreferencesCategories {
  bool isOn(NotificationCategory c) =>
      switch (c) {
        NotificationCategory.mealReminders => mealReminders,
        NotificationCategory.hydration => hydration,
        NotificationCategory.weighIn => weighIn,
        NotificationCategory.programsChallenges => programsChallenges,
        NotificationCategory.rewards => rewards,
        NotificationCategory.prevention => prevention,
        NotificationCategory.campaigns => campaigns,
        NotificationCategory.appTips => appTips,
        NotificationCategory.religiousGreetings => religiousGreetings,
      } ??
      false;
}

/// Réglages modifiés ; les catégories non citées restent identiques.
NotificationPreferences _copy(
  NotificationPreferences p, {
  Map<NotificationCategory, bool> categories = const {},
  NotificationPreferencesMealReminderTimes? times,
  int? weighInWeekday,
  String? quietStart,
  String? quietEnd,
}) {
  final c = p.categories;
  bool? value(NotificationCategory key) => categories[key] ?? c.isOn(key);
  return NotificationPreferences(
    categories: NotificationPreferencesCategories(
      mealReminders: value(NotificationCategory.mealReminders),
      hydration: value(NotificationCategory.hydration),
      weighIn: value(NotificationCategory.weighIn),
      programsChallenges: value(NotificationCategory.programsChallenges),
      rewards: value(NotificationCategory.rewards),
      prevention: value(NotificationCategory.prevention),
      campaigns: value(NotificationCategory.campaigns),
      appTips: value(NotificationCategory.appTips),
      religiousGreetings: value(NotificationCategory.religiousGreetings),
      // En lecture seule : jamais renvoyé.
    ),
    mealReminderTimes: times ?? p.mealReminderTimes,
    weighInWeekday: weighInWeekday ?? p.weighInWeekday,
    quietStart: quietStart ?? p.quietStart,
    quietEnd: quietEnd ?? p.quietEnd,
  );
}

/// Préférences de notification (NOT-03). Chaque changement est enregistré
/// aussitôt ; l'écran garde la valeur précédente en cas d'échec.
class NotificationPreferencesController
    extends AsyncNotifier<NotificationPreferences> {
  /// Dernier échec d'enregistrement, pour le message à afficher.
  Object? lastError;

  @override
  Future<NotificationPreferences> build() => _repo(ref).getPreferences();

  Future<bool> _save(
    NotificationPreferences next, {
    Future<void> Function()? before,
  }) async {
    final previous = state.value;
    state = AsyncData(next);
    try {
      await before?.call();
      state = AsyncData(await _repo(ref).updatePreferences(next));
      lastError = null;
      return true;
    } on Object catch (error) {
      lastError = error;
      if (previous != null) state = AsyncData(previous);
      return false;
    }
  }

  /// Les nouveautés et offres exigent l'accord marketing : il est donné en
  /// même temps.
  Future<bool> toggle(NotificationCategory category, {required bool on}) async {
    final current = state.value;
    if (current == null) return false;
    return _save(
      _copy(current, categories: {category: on}),
      before: category == NotificationCategory.campaigns && on
          ? () => ref.read(profileRepositoryProvider).updateConsents([
              ConsentInput(kind: ConsentKind.marketing, granted: true),
            ])
          : null,
    );
  }

  Future<bool> setMealTime(MealType meal, String time) async {
    final current = state.value;
    if (current == null) return false;
    final t = current.mealReminderTimes;
    return _save(
      _copy(
        current,
        times: NotificationPreferencesMealReminderTimes(
          breakfast: meal == MealType.breakfast ? time : t?.breakfast,
          lunch: meal == MealType.lunch ? time : t?.lunch,
          dinner: meal == MealType.dinner ? time : t?.dinner,
        ),
      ),
    );
  }

  Future<bool> setWeighInDay(int isoWeekday) async {
    final current = state.value;
    if (current == null) return false;
    return _save(_copy(current, weighInWeekday: isoWeekday));
  }

  Future<bool> setQuietHours({String? start, String? end}) async {
    final current = state.value;
    if (current == null) return false;
    return _save(_copy(current, quietStart: start, quietEnd: end));
  }
}

final AsyncNotifierProvider<
  NotificationPreferencesController,
  NotificationPreferences
>
notificationPreferencesProvider = AsyncNotifierProvider(
  NotificationPreferencesController.new,
);

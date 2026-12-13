import 'package:flutter_riverpod/misc.dart';
import 'package:omeo/features/notifications/data/notifications_repository.dart';
import 'package:omeo/mock/fixtures/notifications_fixtures.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo/mock/mock_backend_provider.dart';
import 'package:omeo_api/omeo_api.dart';

/// Centre de notifications simulé : les lectures et les préférences sont
/// gardées pendant la session. Premier lancement et journée vide : aucune
/// notification (NOT-02).
final class NotificationsMockRepository implements NotificationsRepository {
  NotificationsMockRepository(this._backend);

  final MockBackend _backend;

  static const _itemsKey = 'notifications.items';
  static const _prefsKey = 'notifications.preferences';

  /// Taille d'une page, pour démontrer le chargement paresseux.
  static const _pageSize = 20;

  List<Notification> get _items =>
      (_backend.state[_itemsKey] ??=
              _backend.scenario == MockScenario.firstLaunch ||
                  _backend.scenario == MockScenario.emptyDay
              ? <Notification>[]
              : notificationsFixture(DateTime.now()))
          as List<Notification>;

  int get _unread => _items.where((n) => !n.read).length;

  @override
  Future<NotificationsPage> list({
    bool unread = false,
    String? cursor,
    int? limit,
  }) => _backend.call(() {
    final all = unread ? _items.where((n) => !n.read).toList() : _items;
    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = (start + (limit ?? _pageSize)).clamp(0, all.length);
    return NotificationsPage(
      results: all.sublist(start.clamp(0, all.length), end),
      nextCursor: end < all.length ? '$end' : null,
      unreadCount: _unread,
    );
  });

  @override
  Future<int> markRead({List<String> ids = const [], bool all = false}) =>
      _backend.call(() {
        final items = _items;
        for (var i = 0; i < items.length; i++) {
          final n = items[i];
          if (!n.read && (all || ids.contains(n.id))) {
            items[i] = Notification.fromJson({...n.toJson(), 'read': true});
          }
        }
        return _unread;
      });

  @override
  Future<NotificationPreferences> getPreferences() => _backend.call(
    () =>
        (_backend.state[_prefsKey] ??= notificationPreferencesFixture())
            as NotificationPreferences,
  );

  @override
  Future<NotificationPreferences> updatePreferences(
    NotificationPreferences preferences,
  ) => _backend.call(() {
    // L'abonnement reste toujours actif, comme sur l'API.
    final json = preferences.toJson();
    final stored = NotificationPreferences.fromJson({
      ...json,
      'categories': {
        ...json['categories']! as Map<String, Object?>,
        'subscription': true,
      },
    });
    _backend.state[_prefsKey] = stored;
    return stored;
  });

  // Démo : pas de Firebase, les jetons ne vont nulle part.
  @override
  Future<void> registerDevice({
    required String token,
    required RegisterPushDeviceRequestPlatformEnum platform,
    String? appVersion,
  }) async {}

  @override
  Future<void> unregisterDevice(String token) async {}
}

/// Dépôt simulé du module notifications.
List<Override> notificationsMockOverrides() => [
  notificationsRepositoryProvider.overrideWith(
    (ref) => NotificationsMockRepository(ref.watch(mockBackendProvider)),
  ),
];

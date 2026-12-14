import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo_api/omeo_api.dart';

/// Une page du centre de notifications.
typedef NotificationsPage = ListNotifications200Response;

/// Centre de notifications et préférences.
abstract interface class NotificationsRepository {
  /// [unread] : seulement les non lues. [limit] : taille de la page.
  Future<NotificationsPage> list({
    bool unread = false,
    String? cursor,
    int? limit,
  });

  /// Marque comme lues les notifications [ids], ou toutes si [all]. Renvoie
  /// le nombre de non lues restantes.
  Future<int> markRead({List<String> ids = const [], bool all = false});

  Future<NotificationPreferences> getPreferences();

  Future<NotificationPreferences> updatePreferences(
    NotificationPreferences preferences,
  );

  /// Enregistre (ou met à jour) le jeton push de cet appareil.
  Future<void> registerDevice({
    required String token,
    required RegisterPushDeviceRequestPlatformEnum platform,
    String? appVersion,
  });

  /// Retire le jeton push de cet appareil (déconnexion).
  Future<void> unregisterDevice(String token);
}

/// Implémentation sur l'API réelle.
final class NotificationsApiRepository implements NotificationsRepository {
  const NotificationsApiRepository(this._api);

  final NotificationsApi _api;

  @override
  Future<NotificationsPage> list({
    bool unread = false,
    String? cursor,
    int? limit,
  }) => guardApi(
    () => _api.listNotifications(
      unread: unread ? true : null,
      cursor: cursor,
      limit: limit,
    ),
  );

  @override
  Future<int> markRead({List<String> ids = const [], bool all = false}) async {
    final result = await guardApi(
      () => _api.markNotificationsRead(
        markNotificationsReadRequest: MarkNotificationsReadRequest(
          ids: all ? null : ids,
          all: all ? true : null,
        ),
      ),
    );
    return result.unreadCount;
  }

  @override
  Future<NotificationPreferences> getPreferences() =>
      guardApi(_api.getNotificationPreferences);

  @override
  Future<NotificationPreferences> updatePreferences(
    NotificationPreferences preferences,
  ) => guardApi(
    () => _api.updateNotificationPreferences(
      notificationPreferences: preferences,
    ),
  );

  @override
  Future<void> registerDevice({
    required String token,
    required RegisterPushDeviceRequestPlatformEnum platform,
    String? appVersion,
  }) => guardApi(
    () => _api.registerPushDevice(
      registerPushDeviceRequest: RegisterPushDeviceRequest(
        token: token,
        platform: platform,
        appVersion: appVersion,
      ),
    ),
  );

  @override
  Future<void> unregisterDevice(String token) =>
      guardApi(() => _api.unregisterPushDevice(token: token));
}

final Provider<NotificationsRepository> notificationsRepositoryProvider =
    Provider(
      (ref) => NotificationsApiRepository(
        ref.watch(omeoApiProvider).getNotificationsApi(),
      ),
    );

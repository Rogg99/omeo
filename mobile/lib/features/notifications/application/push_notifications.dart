import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/features/notifications/application/notifications_controllers.dart';
import 'package:omeo/features/notifications/data/notifications_repository.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Firebase prêt sur cet appareil. Surchargé au démarrage (faux en démo).
final pushAvailableProvider = Provider<bool>((ref) => false);

/// Notification push touchée ou reçue : lien interne et identifiant.
typedef PushMessage = ({String? notificationId, String? deeplink});

PushMessage _parse(RemoteMessage message) => (
  notificationId: message.data['notification_id'] as String?,
  deeplink: message.data['deeplink'] as String?,
);

/// Jeton push de l'appareil : enregistré auprès de l'API à la connexion et à
/// chaque renouvellement, retiré à la déconnexion. Les échecs ne bloquent
/// jamais l'app (la push est un confort, le centre de notifications reste la
/// source).
class PushController {
  PushController(this._ref);

  final Ref _ref;
  StreamSubscription<String>? _refresh;
  String? _registered;

  bool get _available => _ref.read(pushAvailableProvider);

  NotificationsRepository get _repository =>
      _ref.read(notificationsRepositoryProvider);

  /// Après connexion : demande l'autorisation (Android 13+, iOS), puis
  /// enregistre le jeton. Refus : rien n'est envoyé.
  Future<void> register() async {
    if (!_available) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      // Jeton d'enregistrement FCM (et non l'identifiant d'installation de
      // register()) : c'est ce que l'API envoie avec le SDK Admin.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null) await _send(token);
      await _refresh?.cancel();
      // Renouvellement du jeton d'enregistrement (même raison que getToken).
      // ignore: deprecated_member_use
      _refresh = messaging.onTokenRefresh.listen(
        (token) => unawaited(_send(token)),
      );
    } on Object catch (error) {
      if (kDebugMode) debugPrint('Push : enregistrement ${error.runtimeType}');
    }
  }

  Future<void> _send(String token) async {
    if (token == _registered) return;
    final package = await PackageInfo.fromPlatform();
    await _repository.registerDevice(
      token: token,
      platform: defaultTargetPlatform == TargetPlatform.iOS
          ? RegisterPushDeviceRequestPlatformEnum.ios
          : RegisterPushDeviceRequestPlatformEnum.android,
      appVersion: package.version,
    );
    _registered = token;
  }

  /// Avant la déconnexion (jetons encore valides) : retire l'appareil côté
  /// API et invalide le jeton local, pour ne plus recevoir les push du compte.
  Future<void> unregister() async {
    if (!_available) return;
    await _refresh?.cancel();
    _refresh = null;
    final token = _registered;
    _registered = null;
    try {
      if (token != null) await _repository.unregisterDevice(token);
    } on Object {
      // Le serveur désactive le jeton au premier envoi refusé.
    }
    try {
      // Invalide le jeton d'enregistrement envoyé à l'API (cf. getToken).
      // ignore: deprecated_member_use
      await FirebaseMessaging.instance.deleteToken();
    } on Object {
      // Hors connexion : le jeton sera remplacé à la prochaine connexion.
    }
  }

  /// Notification touchée (app fermée ou en arrière-plan), dont celle qui a
  /// lancé l'app.
  Stream<PushMessage> opened() async* {
    if (!_available) return;
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) yield _parse(initial);
    yield* FirebaseMessaging.onMessageOpenedApp.map(_parse);
  }

  /// Notification reçue pendant que l'app est au premier plan (le système ne
  /// l'affiche pas) : l'app montre un bandeau et rafraîchit la cloche.
  Stream<({String? title, PushMessage message})> foreground() {
    if (!_available) return const Stream.empty();
    return FirebaseMessaging.onMessage.map(
      (m) => (title: m.notification?.title, message: _parse(m)),
    );
  }

  /// Marque la notification ouverte depuis la push comme lue.
  Future<void> markOpened(PushMessage message) async {
    final id = message.notificationId;
    if (id == null) return;
    try {
      await _repository.markRead(ids: [id]);
      _ref
        ..invalidate(notificationsProvider)
        ..invalidate(unreadNotificationsProvider);
    } on Object {
      // Sans réseau : elle restera non lue dans le centre.
    }
  }

  void dispose() => unawaited(_refresh?.cancel());
}

final pushControllerProvider = Provider<PushController>((ref) {
  final controller = PushController(ref);
  ref.onDispose(controller.dispose);
  return controller;
});

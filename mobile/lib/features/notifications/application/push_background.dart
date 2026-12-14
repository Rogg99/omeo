// Ce fichier porte le point d'entrée d'arrière-plan exigé par
// firebase_messaging (`vm:entry-point`) : l'analyseur le traite donc comme un
// programme et signalerait à tort chaque membre public.
// ignore_for_file: unreachable_from_main

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Message reçu en arrière-plan : le système affiche déjà la notification
/// (charge `notification` de FCM), rien à faire ici. Fonction de premier
/// niveau exigée par firebase_messaging.
@pragma('vm:entry-point')
Future<void> _onBackgroundMessage(RemoteMessage message) async {}

/// Initialise Firebase pour les notifications push. Renvoie false si Firebase
/// n'est pas configuré sur cette plateforme (iOS sans GoogleService-Info.plist,
/// fichier google-services.json absent) : l'app fonctionne alors sans push.
Future<bool> initPushNotifications() async {
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);
    return true;
  } on Object catch (error) {
    if (kDebugMode) debugPrint('Push indisponible : ${error.runtimeType}');
    return false;
  }
}

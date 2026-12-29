// Fixtures du centre de notifications, reprises de la maquette NOT-01
// (previews/mobile/screens/09-profil.js).
import 'package:omeo_api/omeo_api.dart';

/// Notifications d'aujourd'hui (non lues) et d'hier (lues), relatives à
/// [now].
List<Notification> notificationsFixture(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  Notification n(
    int i,
    String category,
    String title,
    String body,
    DateTime at, {
    required bool read,
    String? deeplink,
  }) => Notification(
    id: 'f0f0f0f0-2222-4000-8000-00000000000$i',
    category: category,
    title: title,
    body: body,
    deeplink: deeplink,
    createdAt: at.toUtc(),
    read: read,
  );

  return [
    n(
      1,
      'meal_reminders',
      'Et ce déjeuner ?',
      "Tu n'as pas encore enregistré ton déjeuner.",
      today.add(const Duration(hours: 13, minutes: 30)),
      read: false,
      deeplink: 'omeo://journal',
    ),
    n(
      2,
      'rewards',
      'Niveau 4 atteint',
      'Tu es maintenant « Cuisinier ». Bravo !',
      today.add(const Duration(hours: 9, minutes: 12)),
      read: false,
    ),
    n(
      3,
      'programs_challenges',
      'Challenge hydratation',
      'Encore 75 cl pour valider ta journée.',
      today.add(const Duration(hours: 8)),
      read: false,
      deeplink: 'omeo://journal',
    ),
    n(
      4,
      'prevention',
      'Nouveau conseil prévention',
      '3 jours au-dessus de 5 g de sel : voici comment réduire.',
      yesterday.add(const Duration(hours: 19, minutes: 2)),
      read: true,
      deeplink: 'omeo://progress',
    ),
    n(
      5,
      'subscription',
      'Ton essai se termine demain',
      'Garde tes 140 analyses par mois avec Omeo Plus.',
      yesterday.add(const Duration(hours: 10)),
      read: true,
      deeplink: 'omeo://plus',
    ),
    n(
      6,
      'support',
      'Réponse du support',
      'Ta demande « Erreur de synchronisation » a reçu une réponse.',
      yesterday.add(const Duration(hours: 9, minutes: 40)),
      read: true,
      deeplink: 'omeo://help/tickets/d1d1d1d1-3333-4000-8000-000000004821',
    ),
  ];
}

NotificationPreferences notificationPreferencesFixture() =>
    NotificationPreferences.fromJson({
      'categories': {
        'meal_reminders': true,
        'hydration': true,
        'weigh_in': true,
        'programs_challenges': true,
        'rewards': true,
        'prevention': false,
        'campaigns': false,
        'app_tips': true,
        'religious_greetings': true,
        'subscription': true,
      },
      'meal_reminder_times': {
        'breakfast': '08:00',
        'lunch': '12:30',
        'dinner': '19:30',
      },
      'weigh_in_weekday': 1,
      'quiet_start': '22:00',
      'quiet_end': '07:00',
    });

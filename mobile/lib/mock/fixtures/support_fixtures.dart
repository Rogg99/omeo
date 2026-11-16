// Fixtures de l'aide et du support, reprises des maquettes SUP-01 à SUP-04
// (previews/mobile/screens/09-profil.js).
import 'package:omeo_api/omeo_api.dart';

/// Demande « Erreur de synchronisation » (#4821) de la maquette.
const syncTicketId = 'd1d1d1d1-3333-4000-8000-000000004821';

/// Rubriques et questions de la maquette SUP-01.
const _faq = [
  (
    'Analyses photo',
    "Pourquoi l'analyse s'est trompée de plat ?",
    'Une photo prise de haut, avec de la lumière, aide beaucoup.\n\n'
        'Sous les ingrédients, « Pas satisfait ? » te propose les plats '
        'proches ou la recherche dans le catalogue.',
  ),
  (
    'Abonnement',
    'Comment résilier mon abonnement ?',
    "La résiliation se fait dans le store où tu l'as pris : Google Play "
        '› Abonnements, ou Réglages › Apple ID › Abonnements.',
  ),
  (
    'Health Connect',
    'Mes pas ne se synchronisent pas',
    'Dans Health Connect › Autorisations › Omeo, vérifie que « Pas » est '
        "activé, puis rouvre l'app.",
  ),
  (
    'Données & compte',
    'Comment changer mon objectif ?',
    'Profil › Mon corps et mon objectif › Modifier. Omeo recalcule tes '
        'objectifs aussitôt.',
  ),
];

List<ListFaq200ResponseInner> faqFixture() => [
  for (final (i, (category, question, answer)) in _faq.indexed)
    ListFaq200ResponseInner.fromJson({
      'category': category,
      'items': [
        {
          'id': 'a1a1a1a1-4444-4000-8000-00000000000$i',
          'question': question,
          'answer': answer,
        },
      ],
    }),
];

TicketSummary syncTicketSummary(DateTime now) => TicketSummary.fromJson({
  'id': syncTicketId,
  'number': '#4821',
  'subject': 'Erreur de synchronisation',
  'category': 'technical',
  'status': 'waiting_user',
  'has_unread_reply': true,
  'updated_at': now
      .subtract(const Duration(hours: 2))
      .toUtc()
      .toIso8601String(),
});

TicketDetail syncTicketDetail(DateTime now) => TicketDetail.fromJson({
  ...syncTicketSummary(now).toJson(),
  'email': 'awa@exemple.com',
  'messages': [
    {
      'id': 'd2d2d2d2-3333-4000-8000-000000000001',
      'direction': 'inbound',
      'author': null,
      'body':
          'Depuis hier, la jauge reste bloquée à 0 alors que Health Connect '
          'affiche 7 000 pas.',
      'created_at': now
          .subtract(const Duration(days: 1, hours: 2))
          .toUtc()
          .toIso8601String(),
    },
    {
      'id': 'd2d2d2d2-3333-4000-8000-000000000002',
      'direction': 'internal_note',
      'author': 'Aïssatou',
      'body': 'Autorisation « Pas » retirée côté Health Connect.',
      'created_at': now
          .subtract(const Duration(hours: 3))
          .toUtc()
          .toIso8601String(),
    },
    {
      'id': 'd2d2d2d2-3333-4000-8000-000000000003',
      'direction': 'outbound',
      'author': 'Aïssatou',
      'body':
          'Bonjour Awa, merci pour ton message. Dans Health Connect › '
          "Autorisations › Omeo, réactive « Pas », puis rouvre l'app. "
          'Dis-nous si ça ne suffit pas !',
      'created_at': now
          .subtract(const Duration(hours: 2))
          .toUtc()
          .toIso8601String(),
    },
  ],
});

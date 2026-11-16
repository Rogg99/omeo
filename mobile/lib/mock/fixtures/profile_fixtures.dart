// Fixtures du profil et du compte, reprises de la maquette
// previews/mobile/screens/09-profil.js (PRF-03, PRF-09).
import 'package:omeo_api/omeo_api.dart';

/// Objectif calorique renvoyé après une modification du corps ou des
/// objectifs (fixture « après » de PRF-02).
const recalculatedKcal = 2290;

List<ListSocialAccounts200ResponseInner> socialAccountsFixture() => [
  ListSocialAccounts200ResponseInner.fromJson({
    'provider': 'google',
    'email': 'awa.diallo@gmail.com',
  }),
];

List<Session> sessionsFixture(DateTime now) => [
  Session.fromJson({
    'id': 'c1d2e3f4-0000-4000-8000-000000000001',
    'device_name': 'Pixel 8',
    'platform': 'android',
    'app_version': '1.0.0',
    'city': 'Yaoundé',
    'last_used_at': now.toUtc().toIso8601String(),
    'current': true,
  }),
  Session.fromJson({
    'id': 'c1d2e3f4-0000-4000-8000-000000000002',
    'device_name': 'Galaxy A54',
    'platform': 'android',
    'app_version': '1.0.0',
    'city': 'Douala',
    'last_used_at': now
        .subtract(const Duration(days: 12))
        .toUtc()
        .toIso8601String(),
    'current': false,
  }),
];

/// État des consentements ; [marketing] reflète les écritures de la session.
ListConsents200Response consentsFixture({required bool marketing}) =>
    ListConsents200Response.fromJson({
      'consents': [
        {
          'kind': 'terms',
          'granted': true,
          'version': 3,
          'updated_at': '2026-11-09T08:12:00Z',
          'withdrawable': false,
        },
        {
          'kind': 'privacy',
          'granted': true,
          'version': 4,
          'updated_at': '2026-11-09T08:12:00Z',
          'withdrawable': false,
        },
        {
          'kind': 'health_data',
          'granted': true,
          'version': null,
          'updated_at': '2026-11-09T08:12:00Z',
          'withdrawable': false,
        },
        {
          'kind': 'marketing',
          'granted': marketing,
          'version': null,
          'updated_at': '2026-11-09T08:12:00Z',
          'withdrawable': true,
        },
      ],
      'pending_documents': <Object?>[],
    });

DataExport exportFixture(DateTime requestedAt) => DataExport.fromJson({
  'id': 'e0e0e0e0-1111-4000-8000-000000000001',
  'status': 'queued',
  'requested_at': requestedAt.toUtc().toIso8601String(),
  'download_url': null,
  'expires_at': null,
});

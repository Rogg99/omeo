import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/features/profile/application/profile_controllers.dart';
import 'package:omeo/features/profile/data/profile_repository.dart';
import 'package:omeo/mock/auth_mock.dart';
import 'package:omeo/mock/dev_panel.dart';
import 'package:omeo/mock/fixtures/auth_fixtures.dart';
import 'package:omeo/mock/fixtures/profile_fixtures.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo/mock/mock_backend_provider.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_api/omeo_api.dart' as api show Image;

/// Profil, compte et confidentialité simulés. L'utilisateur modifié est
/// gardé dans l'état du faux serveur (partagé avec l'authentification).
final class ProfileMockRepository implements ProfileRepository {
  ProfileMockRepository(this._backend);

  final MockBackend _backend;

  static const _sessionsKey = 'profile.sessions';
  static const _marketingKey = 'profile.marketing';
  static const _exportsKey = 'profile.exports';
  static const _socialKey = 'profile.social';

  List<SocialAccount> get _social =>
      (_backend.state[_socialKey] ??= socialAccountsFixture())
          as List<SocialAccount>;

  List<Session> get _sessions =>
      (_backend.state[_sessionsKey] ??= sessionsFixture(DateTime.now()))
          as List<Session>;

  List<DataExport> get _exports =>
      (_backend.state[_exportsKey] ??= <DataExport>[]) as List<DataExport>;

  /// Fusionne [changes] dans l'utilisateur courant.
  Me _patch(Map<String, Object?> Function(Map<String, Object?> me) changes) {
    final me = changes(currentMockMe(_backend).toJson());
    final updated = Me.fromJson(me);
    _backend.state[meStateKey] = updated;
    return updated;
  }

  @override
  Future<Me> updateProfile(ProfileUpdate update) => _backend.call(() {
    final u = update.toJson();
    return _patch((me) {
      final profile = Map<String, Object?>.of(
        me['profile']! as Map<String, Object?>,
      );
      for (final key in [
        'first_name',
        'last_name',
        'birth_date',
        'sex',
        'city_label',
        'height_cm',
        'target_weight_kg',
        'goals',
        'activity_adjustment',
      ]) {
        if (u.containsKey(key)) profile[key] = u[key];
      }
      final preferences = Map<String, Object?>.of(
        me['preferences']! as Map<String, Object?>,
      );
      for (final key in [
        'theme',
        'unit_weight',
        'unit_height',
        'unit_volume',
      ]) {
        if (u.containsKey(key)) preferences[key] = u[key];
      }
      // Corps ou objectifs modifiés : la fixture « après » du recalcul.
      final recalculated = [
        'height_cm',
        'target_weight_kg',
        'goals',
        'birth_date',
      ].any(u.containsKey);
      return {
        ...me,
        'profile': profile,
        'preferences': preferences,
        if (u['locale'] != null) 'locale': u['locale'],
        if (recalculated)
          'targets': {
            ...me['targets']! as Map<String, Object?>,
            'kcal': recalculatedKcal,
          },
      };
    });
  });

  @override
  Future<api.Image> setAvatar(
    Uint8List jpeg, {
    required String idempotencyKey,
  }) => _backend.call(() {
    final image = api.Image.fromJson({
      'url': 'https://my-omeo.app/mock/avatar-$idempotencyKey.jpg',
      'width': 512,
      'height': 512,
    });
    _patch(
      (me) => {
        ...me,
        'profile': {
          ...me['profile']! as Map<String, Object?>,
          'avatar': image.toJson(),
        },
      },
    );
    return image;
  });

  @override
  Future<void> changePassword({required String next, String? current}) =>
      _backend.call(() {
        if (current != null && current != demoPassword) {
          throw const ProblemFailure(
            status: 400,
            code: ProblemCodes.validationError,
            detail: 'Le mot de passe actuel est incorrect.',
            fieldErrors: {
              'current_password': ['invalid'],
            },
          );
        }
        _sessions.removeWhere((s) => !s.current);
      });

  @override
  Future<List<SocialAccount>> listSocialAccounts() =>
      _backend.call(() => List.of(_social));

  @override
  Future<SocialAccount> linkSocialAccount(LinkSocialAccountRequest request) =>
      _backend.call(() {
        if (_social.any((a) => a.provider.value == request.provider.value)) {
          throw const ProblemFailure(
            status: 409,
            code: ProblemCodes.socialAlreadyLinked,
          );
        }
        final account = SocialAccount.fromJson({
          'provider': request.provider.value,
          'email': 'awa.diallo@${request.provider.value}.example',
        });
        _social.add(account);
        return account;
      });

  @override
  Future<void> unlinkSocialAccount(
    LinkSocialAccountRequestProviderEnum provider,
  ) => _backend.call(() {
    final hasPassword = currentMockMe(_backend).hasPassword ?? true;
    final linked = _social.where((a) => a.provider.value == provider.value);
    if (linked.isEmpty) {
      throw const ProblemFailure(status: 404, code: 'not_found');
    }
    if (!hasPassword && _social.length == 1) {
      throw const ProblemFailure(
        status: 409,
        code: ProblemCodes.lastLoginMethod,
      );
    }
    _social.removeWhere((a) => a.provider.value == provider.value);
  });

  @override
  Future<List<Session>> listSessions() =>
      _backend.call(() => List.of(_sessions));

  @override
  Future<void> revokeSession(String id) =>
      _backend.call(() => _sessions.removeWhere((s) => s.id == id));

  @override
  Future<ListConsents200Response> listConsents() => _backend.call(
    () => consentsFixture(marketing: _backend.state[_marketingKey] == true),
  );

  @override
  Future<List<ConsentState>> updateConsents(List<ConsentInput> consents) =>
      _backend.call(() {
        for (final c in consents) {
          if (c.kind == ConsentKind.marketing) {
            _backend.state[_marketingKey] = c.granted;
          }
        }
        return consentsFixture(
          marketing: _backend.state[_marketingKey] == true,
        ).consents;
      });

  @override
  Future<List<DataExport>> listExports() =>
      _backend.call(() => List.of(_exports));

  @override
  Future<DataExport> requestExport() => _backend.call(() {
    final export = exportFixture(DateTime.now());
    _exports.insert(0, export);
    return export;
  });

  @override
  Future<RequestAccountDeletion200Response> requestDeletion({
    String? password,
    String? reason,
  }) => _backend.call(() {
    if (password != null && password != demoPassword) {
      throw const ProblemFailure(
        status: 422,
        code: ProblemCodes.validationError,
        detail: 'Mot de passe incorrect.',
        fieldErrors: {
          'password': ['invalid'],
        },
      );
    }
    final tier = currentMockMe(_backend).entitlements.tier;
    return RequestAccountDeletion200Response(
      scheduledFor: DateTime.now().toUtc().add(const Duration(days: 30)),
      storeSubscriptionActive: tier == PlanTier.plus,
      storeChannel: tier == PlanTier.plus ? Channel.googlePlay : null,
    );
  });
}

/// Dépôt simulé du profil et panneau de développement. Les tests qui
/// fournissent leur propre panneau passent [devPanel] à `false`.
List<Override> profileMockOverrides({bool devPanel = true}) => [
  profileRepositoryProvider.overrideWith(
    (ref) => ProfileMockRepository(ref.watch(mockBackendProvider)),
  ),
  if (devPanel)
    devPanelProvider.overrideWithValue((context) => const DevPanelScreen()),
];

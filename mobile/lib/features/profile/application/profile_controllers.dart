import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/offline/offline_queue.dart';
import 'package:omeo/features/auth/application/session.dart';
import 'package:omeo/features/auth/data/social_sign_in.dart';
import 'package:omeo/features/profile/application/app_settings.dart';
import 'package:omeo/features/profile/data/photo_picker.dart';
import 'package:omeo/features/profile/data/profile_repository.dart';
import 'package:omeo/features/tracking/application/home_controller.dart';
import 'package:omeo_api/omeo_api.dart' hide Locale;
import 'package:omeo_api/omeo_api.dart' as api show Locale;
import 'package:uuid/uuid.dart';

ProfileRepository _repo(Ref ref) => ref.read(profileRepositoryProvider);

// ───────────────────────────── Profil et préférences ─────────────────────

/// Enregistre une modification du profil (PRF-02, PRF-05, PRF-07, PRF-08).
/// L'API recalcule les objectifs ; l'utilisateur renvoyé remplace l'ancien.
class ProfileSaver extends AsyncNotifier<void> {
  @override
  void build() {}

  /// Utilisateur à jour, ou `null` en cas d'échec (erreur dans l'état).
  Future<Me?> save(ProfileUpdate update) async {
    Me? saved;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      saved = await _repo(ref).updateProfile(update);
      ref.read(meProvider.notifier).set(saved!);
      // Objectifs recalculés : l'accueil doit les relire.
      ref.invalidate(homeProvider);
    });
    return saved;
  }
}

final AsyncNotifierProvider<ProfileSaver, void> profileSaverProvider =
    AsyncNotifierProvider(ProfileSaver.new);

/// Thème du compte (préférence API) vers le mode de Flutter.
ThemeMode themeModeOf(MePreferencesThemeEnum? theme) => switch (theme) {
  MePreferencesThemeEnum.light => ThemeMode.light,
  MePreferencesThemeEnum.dark => ThemeMode.dark,
  _ => ThemeMode.system,
};

/// Apparence et langue (PRF-06, PRF-07) : appliquées tout de suite sur le
/// téléphone, puis enregistrées dans les préférences du compte.
class DisplayPreferences {
  const DisplayPreferences(this._ref);

  final Ref _ref;

  Future<bool> setTheme(ThemeMode mode) async {
    await _ref.read(appSettingsProvider.notifier).setThemeMode(mode);
    final saved = await _ref
        .read(profileSaverProvider.notifier)
        .save(
          ProfileUpdate(
            theme: switch (mode) {
              ThemeMode.light => ProfileUpdateThemeEnum.light,
              ThemeMode.dark => ProfileUpdateThemeEnum.dark,
              ThemeMode.system => ProfileUpdateThemeEnum.system,
            },
          ),
        );
    return saved != null;
  }

  Future<bool> setLanguage(String code) async {
    await _ref.read(appSettingsProvider.notifier).setLanguage(code);
    final locale = api.Locale.values.where((l) => l.value == code).firstOrNull;
    if (locale == null) return false;
    final saved = await _ref
        .read(profileSaverProvider.notifier)
        .save(ProfileUpdate(locale: locale));
    return saved != null;
  }
}

final Provider<DisplayPreferences> displayPreferencesProvider = Provider(
  DisplayPreferences.new,
);

// ───────────────────────────── Photo de profil ─────────────────────────────

/// Nouvelle photo de profil (PRF-01) : choix sur l'appareil, compression,
/// envoi présigné, puis relecture de l'utilisateur.
class AvatarController extends AsyncNotifier<void> {
  static const _uuid = Uuid();

  @override
  void build() {}

  /// Vrai si la photo a changé ; faux si l'utilisateur a annulé ou en cas
  /// d'échec (erreur dans l'état).
  Future<bool> change(PhotoOrigin origin) async {
    var changed = false;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final jpeg = await ref.read(photoPickerProvider).pick(origin);
      if (jpeg == null) return;
      await _repo(ref).setAvatar(jpeg, idempotencyKey: _uuid.v4());
      changed = true;
      ref.invalidate(meProvider);
    });
    return changed;
  }
}

final AsyncNotifierProvider<AvatarController, void> avatarProvider =
    AsyncNotifierProvider(AvatarController.new);

// ───────────────────────────── Compte ─────────────────────────────

final FutureProvider<List<SocialAccount>> socialAccountsProvider =
    FutureProvider.autoDispose((ref) => _repo(ref).listSocialAccounts());

/// Lier ou délier Google et Apple (PRF-03). Le jeton vient de la connexion
/// native de l'appareil ; l'API le vérifie.
class SocialLinker extends AsyncNotifier<void> {
  @override
  void build() {}

  /// Fournisseurs que l'appareil sait ouvrir (aucun sans connexion native).
  Set<LinkSocialAccountRequestProviderEnum> get available {
    final social = ref.read(socialSignInProvider);
    if (social == null) return const {};
    return {
      for (final p in social.available)
        LinkSocialAccountRequestProviderEnum.values.firstWhere(
          (e) => e.value == p.value,
        ),
    };
  }

  /// Compte lié, ou `null` si l'utilisateur a annulé chez le fournisseur.
  Future<SocialAccount?> link(
    LinkSocialAccountRequestProviderEnum provider,
  ) async {
    final social = ref.read(socialSignInProvider);
    if (social == null) return null;
    SocialAccount? linked;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final credential = await social.signIn(
        SocialAuthRequestProviderEnum.values.firstWhere(
          (e) => e.value == provider.value,
        ),
      );
      if (credential == null) return;
      linked = await _repo(ref).linkSocialAccount(
        LinkSocialAccountRequest(
          provider: provider,
          idToken: credential.idToken,
          nonce: credential.nonce,
        ),
      );
      ref.invalidate(socialAccountsProvider);
    });
    return linked;
  }

  Future<bool> unlink(LinkSocialAccountRequestProviderEnum provider) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repo(ref).unlinkSocialAccount(provider);
      ref.invalidate(socialAccountsProvider);
    });
    return !state.hasError;
  }
}

final AsyncNotifierProvider<SocialLinker, void> socialLinkerProvider =
    AsyncNotifierProvider(SocialLinker.new);

final FutureProvider<List<Session>> sessionsProvider =
    FutureProvider.autoDispose((ref) => _repo(ref).listSessions());

/// Déconnexion d'un autre appareil (PRF-03).
class SessionRevoker extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<bool> revoke(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repo(ref).revokeSession(id);
      ref.invalidate(sessionsProvider);
    });
    return !state.hasError;
  }
}

final AsyncNotifierProvider<SessionRevoker, void> sessionRevokerProvider =
    AsyncNotifierProvider(SessionRevoker.new);

/// Changement ou définition du mot de passe (PRF-04).
class PasswordChanger extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<bool> change({required String next, String? current}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repo(ref).changePassword(next: next, current: current);
      // Les autres sessions sont révoquées par l'API.
      ref
        ..invalidate(sessionsProvider)
        ..invalidate(meProvider);
    });
    return !state.hasError;
  }
}

final AsyncNotifierProvider<PasswordChanger, void> passwordChangerProvider =
    AsyncNotifierProvider(PasswordChanger.new);

/// Issue d'une demande de déconnexion (PRF-10).
enum SignOutOutcome { signedOut, pendingWrites }

/// Déconnexion : les saisies en attente partent d'abord, pour ne rien
/// perdre.
class SignOutController extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<SignOutOutcome> signOut({required bool allDevices}) async {
    var outcome = SignOutOutcome.signedOut;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final queue = ref.read(offlineQueueProvider);
      if ((await queue.watch().first).isNotEmpty) {
        await queue.replay();
        if ((await queue.watch().first).isNotEmpty) {
          outcome = SignOutOutcome.pendingWrites;
          return;
        }
      }
      await ref.read(sessionProvider.notifier).signOut(allDevices: allDevices);
    });
    return outcome;
  }
}

final AsyncNotifierProvider<SignOutController, void> signOutProvider =
    AsyncNotifierProvider(SignOutController.new);

// ───────────────────────────── Confidentialité ─────────────────────────────

final FutureProvider<ListConsents200Response> consentsProvider =
    FutureProvider.autoDispose((ref) => _repo(ref).listConsents());

/// Accorde ou retire un consentement facultatif (PRF-09).
class ConsentWriter extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<bool> set(ConsentKind kind, {required bool granted}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repo(
        ref,
      ).updateConsents([ConsentInput(kind: kind, granted: granted)]);
      ref.invalidate(consentsProvider);
    });
    return !state.hasError;
  }
}

final AsyncNotifierProvider<ConsentWriter, void> consentWriterProvider =
    AsyncNotifierProvider(ConsentWriter.new);

final FutureProvider<List<DataExport>> exportsProvider =
    FutureProvider.autoDispose((ref) => _repo(ref).listExports());

/// Demande d'export des données (PRF-06, PRF-09).
class ExportRequester extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<bool> request() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repo(ref).requestExport();
      ref.invalidate(exportsProvider);
    });
    return !state.hasError;
  }
}

final AsyncNotifierProvider<ExportRequester, void> exportRequesterProvider =
    AsyncNotifierProvider(ExportRequester.new);

// ───────────────────────────── Suppression ─────────────────────────────

/// Raisons proposées au départ (PRF-11), envoyées telles quelles à l'API.
enum DeletionReason { tooMuchInput, inaccurate, price, pause, other }

extension DeletionReasonKey on DeletionReason {
  String get key => switch (this) {
    DeletionReason.tooMuchInput => 'too_much_input',
    DeletionReason.inaccurate => 'inaccurate',
    DeletionReason.price => 'price',
    DeletionReason.pause => 'break',
    DeletionReason.other => 'other',
  };
}

/// Suppression du compte (PRF-12). En cas de succès, la session locale est
/// fermée : l'API a déjà révoqué toutes les sessions.
class AccountDeleter extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<RequestAccountDeletion200Response?> delete({
    String? password,
    DeletionReason? reason,
  }) async {
    RequestAccountDeletion200Response? result;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      result = await _repo(
        ref,
      ).requestDeletion(password: password, reason: reason?.key);
      await ref.read(sessionProvider.notifier).expire();
    });
    return result;
  }
}

final AsyncNotifierProvider<AccountDeleter, void> accountDeleterProvider =
    AsyncNotifierProvider(AccountDeleter.new);

// ───────────────────────────── Développement ─────────────────────────────

/// Panneau de développement (5 appuis sur la version, PRF-06). `null` hors
/// des flavors mock et dev : surchargé dans lib/mock.
final Provider<WidgetBuilder?> devPanelProvider = Provider((ref) => null);

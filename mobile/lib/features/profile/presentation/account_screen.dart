import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/auth/application/session.dart';
import 'package:omeo/features/auth/presentation/auth_widgets.dart';
import 'package:omeo/features/profile/application/profile_controllers.dart';
import 'package:omeo/features/profile/data/profile_repository.dart';
import 'package:omeo/features/profile/presentation/goal_labels.dart';
import 'package:omeo/features/profile/presentation/profile_widgets.dart';
import 'package:omeo/features/profile/presentation/settings_screens.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/theme/tokens.g.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// Mon compte (PRF-03) : identifiants, modes de connexion liés, appareils
/// connectés, déconnexion partout.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final me = ref.watch(meProvider).value;
    final hasPassword = me?.hasPassword ?? true;

    return SettingsPage(
      title: l.appProfileAccount,
      children: [
        GroupLabel(l.appProfileCredentials, first: true),
        OmeoList(
          children: [
            OmeoListTile(
              icon: OmeoIcons.mail,
              iconTone: OmeoTone.neutral,
              title: l.appProfileEmail,
              subtitle: me == null
                  ? null
                  : me.emailVerified
                  ? l.appProfileEmailVerified(me.email)
                  : l.appProfileEmailUnverified(me.email),
              showChevron: false,
            ),
            OmeoListTile(
              icon: OmeoIcons.lock,
              iconTone: OmeoTone.neutral,
              title: l.appProfilePassword,
              subtitle: hasPassword
                  ? l.appProfilePasswordSet
                  : l.appProfilePasswordNone,
              onTap: () => unawaited(
                showPasswordSheet(context, hasPassword: hasPassword),
              ),
            ),
          ],
        ),
        GroupLabel(l.appProfileSignInMethods),
        AsyncSection<List<SocialAccount>>(
          provider: socialAccountsProvider,
          errorTitle: l.appProfileLoadError,
          onRetry: () => ref.invalidate(socialAccountsProvider),
          skeletonHeight: 128,
          builder: (context, accounts) => _SocialAccounts(accounts: accounts),
        ),
        GroupLabel(l.appProfileDevices),
        AsyncSection<List<Session>>(
          provider: sessionsProvider,
          errorTitle: l.appProfileLoadError,
          onRetry: () => ref.invalidate(sessionsProvider),
          builder: (context, sessions) => _Sessions(sessions: sessions),
        ),
        const SizedBox(height: OmeoTokens.space4),
        OmeoButton(
          label: l.appProfileLogoutEverywhere,
          variant: OmeoButtonVariant.outline,
          size: OmeoButtonSize.medium,
          onPressed: () => unawaited(showSignOutSheet(context)),
        ),
      ],
    );
  }
}

/// Google et Apple : liés ou non, avec Lier (si l'appareil sait ouvrir le
/// fournisseur) et Délier (après confirmation). Un fournisseur ni lié ni
/// disponible sur l'appareil (Apple pour l'instant) n'est pas affiché.
class _SocialAccounts extends ConsumerWidget {
  const _SocialAccounts({required this.accounts});

  final List<SocialAccount> accounts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final linker = ref.read(socialLinkerProvider.notifier);
    final busy = ref.watch(socialLinkerProvider).isLoading;
    final available = linker.available;

    String name(LinkSocialAccountRequestProviderEnum p) =>
        p == LinkSocialAccountRequestProviderEnum.google
        ? l.appProfileProviderGoogle
        : l.appProfileProviderApple;

    String failure(Object error, String provider) => switch (error) {
      ProblemFailure(code: ProblemCodes.socialAlreadyLinked) =>
        l.appProfileSocialAlreadyLinked,
      ProblemFailure(code: ProblemCodes.socialInUse) => l.appProfileSocialInUse(
        provider,
      ),
      ProblemFailure(code: ProblemCodes.lastLoginMethod) =>
        l.appProfileLastLoginMethod,
      _ => failureMessage(l, error),
    };

    Future<void> link(LinkSocialAccountRequestProviderEnum p) async {
      final account = await linker.link(p);
      if (!context.mounted) return;
      final error = ref.read(socialLinkerProvider).error;
      if (error != null) {
        showOmeoToast(context, failure(error, name(p)));
      } else if (account != null) {
        showOmeoToast(context, l.appProfileLinkedDone(name(p)));
      }
    }

    Future<void> unlink(LinkSocialAccountRequestProviderEnum p) async {
      final confirmed = await showUnlinkSheet(context, provider: name(p));
      if (confirmed != true || !context.mounted) return;
      final ok = await linker.unlink(p);
      if (!context.mounted) return;
      showOmeoToast(
        context,
        ok
            ? l.appProfileUnlinkedDone(name(p))
            : failure(ref.read(socialLinkerProvider).error!, name(p)),
      );
    }

    return OmeoList(
      children: [
        for (final provider in LinkSocialAccountRequestProviderEnum.values)
          if (available.contains(provider) ||
              accounts.any((a) => a.provider.value == provider.value))
            Builder(
              builder: (context) {
                final linked = accounts
                    .where((a) => a.provider.value == provider.value)
                    .firstOrNull;
                final Widget? action;
                if (linked != null) {
                  action = TextButton(
                    style: TextButton.styleFrom(foregroundColor: t.danger),
                    onPressed: busy ? null : () => unawaited(unlink(provider)),
                    child: Semantics(
                      label: l.appProfileUnlinkLabel(name(provider)),
                      excludeSemantics: true,
                      child: Text(l.appProfileUnlink),
                    ),
                  );
                } else if (available.contains(provider)) {
                  action = TextButton(
                    onPressed: busy ? null : () => unawaited(link(provider)),
                    child: Semantics(
                      label: l.appProfileLinkLabel(name(provider)),
                      excludeSemantics: true,
                      child: Text(l.appProfileLink),
                    ),
                  );
                } else {
                  action = null;
                }
                return OmeoListTile(
                  icon: OmeoIcons.link,
                  iconTone: OmeoTone.neutral,
                  title: name(provider),
                  subtitle: linked == null
                      ? l.appProfileNotLinked
                      : linked.email == null
                      ? l.appProfileLinked
                      : l.appProfileLinkedEmail(linked.email!),
                  showChevron: false,
                  trailing: action,
                );
              },
            ),
      ],
    );
  }
}

/// Confirmation avant de délier : `true` si l'utilisateur confirme.
Future<bool?> showUnlinkSheet(
  BuildContext context, {
  required String provider,
}) {
  final l = AppLocalizations.of(context);
  return showOmeoSheet<bool>(
    context: context,
    title: l.appProfileUnlinkTitle(provider),
    closeLabel: l.commonActionClose,
    builder: (sheetContext) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.appProfileUnlinkBody(provider)),
        const SizedBox(height: OmeoTokens.space5),
        OmeoButton(
          label: l.appProfileUnlink,
          variant: OmeoButtonVariant.danger,
          onPressed: () => Navigator.of(sheetContext).pop(true),
        ),
        const SizedBox(height: OmeoTokens.space2),
        OmeoButton(
          label: l.commonActionCancel,
          variant: OmeoButtonVariant.ghost,
          onPressed: () => Navigator.of(sheetContext).pop(false),
        ),
      ],
    ),
  );
}

class _Sessions extends ConsumerWidget {
  const _Sessions({required this.sessions});

  final List<Session> sessions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final revoking = ref.watch(sessionRevokerProvider).isLoading;

    Future<void> revoke(Session s) async {
      final ok = await ref.read(sessionRevokerProvider.notifier).revoke(s.id);
      if (!context.mounted) return;
      showOmeoToast(
        context,
        ok
            ? l.appProfileDeviceRevoked
            : failureMessage(l, ref.read(sessionRevokerProvider).error!),
      );
    }

    // Anciennes sessions, ouvertes avant l'envoi du modèle de l'appareil.
    String name(Session s) => s.deviceName.trim().isEmpty
        ? l.appProfileDeviceUnnamed(s.platform)
        : s.deviceName;

    return OmeoList(
      children: [
        for (final s in sessions)
          OmeoListTile(
            icon: OmeoIcons.phone,
            iconTone: OmeoTone.neutral,
            title: s.current ? l.appProfileDeviceThis(name(s)) : name(s),
            subtitle: s.city == null
                ? l.appProfileDeviceSeen(
                    context.dateTime(s.lastUsedAt.toLocal()),
                  )
                : l.appProfileDeviceSeenIn(
                    s.city!,
                    context.dateTime(s.lastUsedAt.toLocal()),
                  ),
            showChevron: false,
            trailing: s.current
                ? OmeoTag(l.appProfileDeviceCurrent)
                : TextButton(
                    style: TextButton.styleFrom(foregroundColor: t.danger),
                    onPressed: revoking ? null : () => unawaited(revoke(s)),
                    child: Semantics(
                      label: l.appProfileDeviceRevokeLabel(name(s)),
                      excludeSemantics: true,
                      child: Text(l.appProfileDeviceRevoke),
                    ),
                  ),
          ),
      ],
    );
  }
}

/// Feuille « Modifier le mot de passe » (PRF-04), avec les règles vérifiées
/// en direct. Un compte social sans mot de passe peut en définir un.
Future<void> showPasswordSheet(
  BuildContext context, {
  required bool hasPassword,
}) {
  final l = AppLocalizations.of(context);
  return showOmeoSheet<void>(
    context: context,
    title: hasPassword
        ? l.appProfilePasswordTitle
        : l.appProfilePasswordDefineTitle,
    closeLabel: l.commonActionClose,
    builder: (_) => PasswordForm(hasPassword: hasPassword),
  );
}

class PasswordForm extends ConsumerStatefulWidget {
  const PasswordForm({required this.hasPassword, super.key});

  final bool hasPassword;

  @override
  ConsumerState<PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends ConsumerState<PasswordForm> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscured = true;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _mismatch => _confirm.text.isNotEmpty && _confirm.text != _next.text;

  bool get _ready =>
      (!widget.hasPassword || _current.text.isNotEmpty) &&
      PasswordRules.allMet(_next.text) &&
      _confirm.text == _next.text;

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    final ok = await ref
        .read(passwordChangerProvider.notifier)
        .change(
          next: _next.text,
          current: widget.hasPassword ? _current.text : null,
        );
    if (!mounted) return;
    if (ok) {
      unawaited(HapticFeedback.lightImpact());
      Navigator.of(context).pop();
      showOmeoToast(
        context,
        l.appProfilePasswordUpdated,
        icon: OmeoIcons.check,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(passwordChangerProvider);
    final toggle = ObscureToggle(
      obscured: _obscured,
      onToggle: () => setState(() => _obscured = !_obscured),
      showLabel: l.appAuthShowPassword,
      hideLabel: l.appAuthHidePassword,
    );
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.hasPassword) ...[
            OmeoTextField(
              controller: _current,
              hint: l.appProfilePasswordCurrent,
              icon: OmeoIcons.lock,
              obscure: _obscured,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
          ],
          OmeoTextField(
            controller: _next,
            hint: l.appProfilePasswordNew,
            icon: OmeoIcons.key,
            obscure: _obscured,
            trailing: toggle,
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          OmeoTextField(
            controller: _confirm,
            hint: l.appProfilePasswordConfirm,
            icon: OmeoIcons.shieldCheck,
            obscure: _obscured,
            autofillHints: const [AutofillHints.newPassword],
            state: _mismatch ? OmeoFieldState.error : OmeoFieldState.normal,
            error: _mismatch ? l.appAuthPasswordMismatch : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: OmeoTokens.space3),
          PasswordRulesCard(password: _next.text),
          if (state.error != null) ...[
            const SizedBox(height: OmeoTokens.space3),
            Semantics(
              liveRegion: true,
              child: Text(
                failureMessage(l, state.error!),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.omeo.danger,
                ),
              ),
            ),
          ],
          const SizedBox(height: OmeoTokens.space4),
          OmeoButton(
            label: l.appProfilePasswordSubmit,
            loading: state.isLoading,
            onPressed: _ready && !state.isLoading
                ? () => unawaited(_submit())
                : null,
          ),
        ],
      ),
    );
  }
}

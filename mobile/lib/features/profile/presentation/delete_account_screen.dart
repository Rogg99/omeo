import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/auth/application/session.dart';
import 'package:omeo/features/auth/presentation/auth_widgets.dart';
import 'package:omeo/features/profile/application/profile_controllers.dart';
import 'package:omeo/features/profile/presentation/goal_labels.dart';
import 'package:omeo/features/profile/presentation/settings_screens.dart';
import 'package:omeo_api/omeo_api.dart';

/// Supprimer mon compte, étape 1 (PRF-11) : conséquences, abonnement store
/// à résilier soi-même, raison facultative.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({
    required this.onManageStoreSubscription,
    super.key,
  });

  final VoidCallback onManageStoreSubscription;

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  DeletionReason? _reason;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final me = ref.watch(meProvider).value;
    final store = l.appProfileStoreName(storeKey());
    final storeSubscription = me?.entitlements.tier == PlanTier.plus;
    final consequences = [
      (
        OmeoIcons.x,
        OmeoTone.danger,
        l.appProfileDeleteErase,
        l.appProfileDeleteEraseSub,
      ),
      (
        OmeoIcons.x,
        OmeoTone.danger,
        l.appProfileDeleteFinal,
        l.appProfileDeleteFinalSub,
      ),
      if (storeSubscription)
        (
          OmeoIcons.alert,
          OmeoTone.warning,
          l.appProfileDeleteStore(store),
          l.appProfileDeleteStoreSub(store),
        ),
    ];

    return BottomActionsScaffold(
      header: OmeoTopBar(
        title: l.appProfileDeleteTitle,
        backLabel: l.commonActionBack,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HeroBadge(OmeoIcons.trash, tone: OmeoTone.danger),
          const SizedBox(height: OmeoTokens.space4),
          ScreenTitle(
            l.appProfileDeleteHeading,
            subtitle: l.appProfileDeleteIntro,
            large: false,
          ),
          const SizedBox(height: OmeoTokens.space4),
          OmeoList(
            children: [
              for (final (icon, tone, title, sub) in consequences)
                OmeoListTile(
                  leading: BadgeIcon(icon, tone: tone, size: BadgeSize.small),
                  title: title,
                  subtitle: sub,
                  showChevron: false,
                ),
            ],
          ),
          if (storeSubscription) ...[
            const SizedBox(height: OmeoTokens.space4),
            OmeoButton(
              label: l.appProfileManageStore(store),
              icon: OmeoIcons.store,
              variant: OmeoButtonVariant.outline,
              size: OmeoButtonSize.medium,
              onPressed: widget.onManageStoreSubscription,
            ),
          ],
          const SizedBox(height: OmeoTokens.space6),
          Eyebrow(l.appProfileDeleteReason, color: t.text2),
          const SizedBox(height: OmeoTokens.space2),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final reason in DeletionReason.values)
                OmeoChip(
                  label: l.appProfileReason(reason.key),
                  selected: _reason == reason,
                  onTap: () => setState(
                    () => _reason = _reason == reason ? null : reason,
                  ),
                ),
            ],
          ),
        ],
      ),
      actions: [
        OmeoButton(
          label: l.appProfileDeleteContinue,
          variant: OmeoButtonVariant.danger,
          onPressed: me == null
              ? null
              : () => unawaited(
                  showDeleteConfirmation(context, me: me, reason: _reason),
                ),
        ),
        OmeoButton(
          label: l.appProfileDeleteKeep,
          variant: OmeoButtonVariant.ghost,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

/// Confirmation forte (PRF-12) : ressaisie du mot de passe si le compte en
/// a un.
Future<void> showDeleteConfirmation(
  BuildContext context, {
  required Me me,
  DeletionReason? reason,
}) => showDialog<void>(
  context: context,
  builder: (_) => DeleteConfirmDialog(me: me, reason: reason),
);

class DeleteConfirmDialog extends ConsumerStatefulWidget {
  const DeleteConfirmDialog({required this.me, super.key, this.reason});

  final Me me;
  final DeletionReason? reason;

  @override
  ConsumerState<DeleteConfirmDialog> createState() =>
      _DeleteConfirmDialogState();
}

class _DeleteConfirmDialogState extends ConsumerState<DeleteConfirmDialog> {
  final _password = TextEditingController();
  bool _obscured = true;

  bool get _needsPassword => widget.me.hasPassword ?? true;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(accountDeleterProvider.notifier)
        .delete(
          password: _needsPassword ? _password.text : null,
          reason: widget.reason,
        );
    if (result == null) return;
    // La session est fermée : la garde ramène à l'accueil public, le
    // message reste visible.
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l.appProfileDeleteDone(
            AccountDateFormat(
              context,
            ).mediumDate(result.scheduledFor.toLocal()),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(accountDeleterProvider);
    final ready = !_needsPassword || _password.text.isNotEmpty;

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l.appProfileDeleteConfirmTitle,
                style: text.headlineSmall,
              ),
            ),
            const SizedBox(height: OmeoTokens.space2),
            Text(
              _needsPassword
                  ? l.appProfileDeleteConfirmBody(widget.me.email)
                  : l.appProfileDeleteConfirmBodySocial(widget.me.email),
              style: text.bodyMedium?.copyWith(color: t.text2),
            ),
            if (_needsPassword) ...[
              const SizedBox(height: OmeoTokens.space4),
              OmeoTextField(
                controller: _password,
                hint: l.appAuthPassword,
                icon: OmeoIcons.lock,
                obscure: _obscured,
                autofocus: true,
                autofillHints: const [AutofillHints.password],
                trailing: ObscureToggle(
                  obscured: _obscured,
                  onToggle: () => setState(() => _obscured = !_obscured),
                  showLabel: l.appAuthShowPassword,
                  hideLabel: l.appAuthHidePassword,
                ),
                state: state.hasError
                    ? OmeoFieldState.error
                    : OmeoFieldState.normal,
                error: state.hasError ? failureMessage(l, state.error!) : null,
                onChanged: (_) => setState(() {}),
              ),
            ] else if (state.hasError) ...[
              const SizedBox(height: OmeoTokens.space3),
              Text(
                failureMessage(l, state.error!),
                style: text.bodySmall?.copyWith(color: t.danger),
              ),
            ],
            const SizedBox(height: OmeoTokens.space4),
            OmeoButton(
              label: l.appProfileDeleteConfirm,
              variant: OmeoButtonVariant.danger,
              size: OmeoButtonSize.medium,
              loading: state.isLoading,
              onPressed: ready && !state.isLoading
                  ? () => unawaited(_delete())
                  : null,
            ),
            const SizedBox(height: 4),
            OmeoButton(
              label: l.commonActionCancel,
              variant: OmeoButtonVariant.ghost,
              size: OmeoButtonSize.medium,
              onPressed: state.isLoading
                  ? null
                  : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

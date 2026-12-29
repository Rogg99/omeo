import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/app/failures.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_client/api_failure.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/buttons.dart';
import 'package:omeo_ui/widgets/feedback.dart';
import 'package:omeo_ui/widgets/inputs.dart';
import 'package:omeo_ui/widgets/lists.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';

/// Noms des opérateurs mobile money (marques, non traduites).
const operatorNames = {
  'mtn_momo': 'MTN MoMo',
  'orange_money': 'Orange Money',
  'moov_money': 'Moov Money',
  'wave': 'Wave',
  'free_money': 'Free Money',
  'tmoney': 'T-Money',
  'airtel_money': 'Airtel Money',
  'mpesa': 'M-Pesa',
};

String operatorName(String? key) => operatorNames[key] ?? key ?? '';

final FutureProvider<AnnotatorPayoutMethod> payoutMethodProvider =
    FutureProvider.autoDispose<AnnotatorPayoutMethod>(
      (ref) => ref.watch(annotRepositoryProvider).payoutMethod(),
    );

/// Profil de paiement (F15) : choix à toucher pour l'opérateur, numéro
/// vérifié par code SMS. Premier écran après l'invitation ; aussi ouvert
/// depuis l'onglet Moi pour modifier ses coordonnées.
class PayoutScreen extends ConsumerWidget {
  const PayoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final method = ref.watch(payoutMethodProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.annotPayoutTitle),
        automaticallyImplyLeading: context.canPop(),
      ),
      body: SafeArea(
        child: switch (method) {
          AsyncData(:final value) => _PayoutForm(initial: value),
          AsyncError(:final error) => EmptyState(
            icon: OmeoIcons.wifiOff,
            title: failureMessage(
              l10n,
              error is ApiFailure ? error : const UnexpectedFailure(),
            ),
            actionLabel: l10n.annotHomeRefresh,
            onAction: () => ref.invalidate(payoutMethodProvider),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _PayoutForm extends ConsumerStatefulWidget {
  const _PayoutForm({required this.initial});

  final AnnotatorPayoutMethod initial;

  @override
  ConsumerState<_PayoutForm> createState() => _PayoutFormState();
}

class _PayoutFormState extends ConsumerState<_PayoutForm> {
  late String? _operator =
      widget.initial.operator_ ??
      (widget.initial.operators.length == 1
          ? widget.initial.operators.first
          : null);
  final _phone = TextEditingController();
  late final _holder = TextEditingController(text: widget.initial.holderName);
  late final _legal = TextEditingController(text: widget.initial.legalName);
  final _code = TextEditingController();
  late bool _owner = widget.initial.verified;
  late bool _awaitingCode = widget.initial.pendingVerification;
  String _sentTo = '';
  bool _busy = false;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _phone.dispose();
    _holder.dispose();
    _legal.dispose();
    _code.dispose();
    super.dispose();
  }

  String _message(AppLocalizations l10n, ApiFailure failure) =>
      switch (failure) {
        ProblemFailure(code: 'invalid_code') => l10n.annotPayoutCodeInvalid,
        ProblemFailure(code: 'too_many_codes') => l10n.annotPayoutTooMany,
        ProblemFailure(code: 'sms_unavailable') =>
          l10n.annotPayoutSmsUnavailable,
        _ => failureMessage(l10n, failure),
      };

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _fieldErrors = const {};
    });
    try {
      await action();
    } on ProblemFailure catch (e) {
      if (mounted) {
        setState(() {
          _fieldErrors = {
            for (final field in e.fieldErrors.keys)
              field: l10n.annotPayoutFieldInvalid,
          };
          _error = _fieldErrors.isEmpty ? _message(l10n, e) : null;
        });
      }
    } on ApiFailure catch (e) {
      if (mounted) setState(() => _error = _message(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() => _run(() async {
    final repo = ref.read(annotRepositoryProvider);
    final phone = _phone.text.trim().isEmpty
        ? null
        : _phone.text.replaceAll(RegExp(r'[\s.\-()]'), '');
    final result = await repo.setPayoutMethod(
      AnnotatorPayoutMethodInput(
        operator_: _operator ?? '',
        // Champ vide en modification : le numéro vérifié est gardé.
        phone: phone ?? '',
        holderName: _holder.text.trim(),
        legalName: _legal.text.trim(),
        ownerConfirmed: _owner,
      ),
    );
    if (!mounted) return;
    if (result.pendingVerification) {
      setState(() {
        _awaitingCode = true;
        _sentTo = phone ?? '';
      });
    } else {
      await _done(AppLocalizations.of(context).annotPayoutSaved);
    }
  });

  Future<void> _verify() => _run(() async {
    final code = _code.text.trim();
    if (code.length != 6) return;
    await ref.read(annotRepositoryProvider).verifyPayout(code);
    if (mounted) await _done(AppLocalizations.of(context).annotPayoutVerified);
  });

  Future<void> _resend() => _run(() async {
    await ref.read(annotRepositoryProvider).resendPayoutCode();
    if (mounted) {
      showOmeoToast(context, AppLocalizations.of(context).annotPayoutResent);
    }
  });

  Future<void> _done(String message) async {
    showOmeoToast(context, message, icon: OmeoIcons.check);
    ref.invalidate(payoutMethodProvider);
    await ref.read(sessionProvider.notifier).refresh();
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/today');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final t = context.omeo;
    final initial = widget.initial;

    if (_awaitingCode) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text(l10n.annotPayoutCodeTitle, style: text.titleLarge),
          const SizedBox(height: 8),
          Text(
            l10n.annotPayoutCodeSubtitle(
              _sentTo.isNotEmpty ? _sentTo : (initial.phoneMasked ?? ''),
            ),
          ),
          const SizedBox(height: 20),
          OmeoTextField(
            controller: _code,
            label: l10n.annotPayoutCodeField,
            icon: OmeoIcons.key,
            error: _error,
            maxLength: 6,
            autofocus: true,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _verify(),
          ),
          const SizedBox(height: 20),
          OmeoButton(
            label: l10n.annotPayoutVerify,
            loading: _busy,
            onPressed: _verify,
          ),
          const SizedBox(height: 8),
          OmeoButton(
            label: l10n.annotPayoutResend,
            variant: OmeoButtonVariant.ghost,
            onPressed: _busy ? null : _resend,
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text(l10n.annotPayoutSubtitle),
        const SizedBox(height: 20),
        Text(l10n.annotPayoutOperator, style: text.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final key in initial.operators)
              OmeoChip(
                label: operatorName(key),
                selected: _operator == key,
                onTap: () => setState(() => _operator = key),
              ),
          ],
        ),
        if (_fieldErrors['operator'] case final error?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              error,
              style: text.bodySmall?.copyWith(color: t.danger),
            ),
          ),
        const SizedBox(height: 20),
        OmeoTextField(
          controller: _phone,
          label: l10n.annotPayoutPhone,
          hint: initial.phoneMasked ?? l10n.annotPayoutPhoneHint,
          help: initial.phoneMasked == null ? l10n.annotPayoutPhoneHint : null,
          icon: OmeoIcons.phone,
          error: _fieldErrors['phone'],
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9+ ]')),
          ],
        ),
        const SizedBox(height: 16),
        OmeoTextField(
          controller: _holder,
          label: l10n.annotPayoutHolder,
          icon: OmeoIcons.user,
          error: _fieldErrors['holder_name'],
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
        ),
        const SizedBox(height: 16),
        OmeoTextField(
          controller: _legal,
          label: l10n.annotPayoutLegal,
          icon: OmeoIcons.file,
          error: _fieldErrors['legal_name'],
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 12),
        CheckboxListTile(
          value: _owner,
          onChanged: (value) => setState(() => _owner = value ?? false),
          title: Text(l10n.annotPayoutOwner),
          subtitle: _fieldErrors['owner_confirmed'] == null
              ? null
              : Text(
                  _fieldErrors['owner_confirmed']!,
                  style: TextStyle(color: t.danger),
                ),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
        if (_error case final error?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(error, style: TextStyle(color: t.danger)),
          ),
        const SizedBox(height: 20),
        OmeoButton(
          label: l10n.annotPayoutSave,
          loading: _busy,
          onPressed: _save,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            OmeoIcon(OmeoIcons.lock, size: 16, color: t.text2),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.annotPayoutPrivacy,
                style: text.bodySmall?.copyWith(color: t.text2),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

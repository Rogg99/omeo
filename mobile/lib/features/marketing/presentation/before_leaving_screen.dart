import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/marketing/data/marketing_repository.dart';
import 'package:omeo_api/omeo_api.dart'
    show
        CancelFlowResult,
        CancelFlowResultStatusEnum,
        CancelReason,
        RetentionOfferKind,
        RetentionOfferOffer;
import 'package:omeo_client/api_failure.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/theme/tokens.g.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// Destinations du parcours, fournies par le routeur.
typedef BeforeLeavingNavigation = ({
  VoidCallback onBack,

  /// Ouvre la gestion de l'abonnement (store ou site) pour résilier.
  VoidCallback onProceed,
});

/// « Avant de partir » : un motif, puis au plus une offre adaptée. La
/// résiliation reste toujours possible en un geste : aucune offre ne bloque.
class BeforeLeavingScreen extends ConsumerStatefulWidget {
  const BeforeLeavingScreen({required this.navigation, super.key});

  final BeforeLeavingNavigation navigation;

  @override
  ConsumerState<BeforeLeavingScreen> createState() =>
      _BeforeLeavingScreenState();
}

class _BeforeLeavingScreenState extends ConsumerState<BeforeLeavingScreen> {
  CancelFlowResult? _result;
  bool _busy = false;

  Future<void> _guard(Future<void> Function() body) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await body();
    } on ApiFailure catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failureMessage(l, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _choose(CancelReason reason) => _guard(() async {
    final result = await ref
        .read(marketingRepositoryProvider)
        .startCancelFlow(reason);
    if (!mounted) return;
    if (result.offerKind == RetentionOfferKind.none ||
        result.status != CancelFlowResultStatusEnum.offered) {
      widget.navigation.onProceed();
      return;
    }
    setState(() => _result = result);
  });

  Future<void> _answer({required bool accept}) => _guard(() async {
    final result = _result;
    if (result == null) return;
    await ref
        .read(marketingRepositoryProvider)
        .answerOffer(result.id, accept: accept);
    if (!mounted) return;
    if (accept) {
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.appLeavingAccepted)));
      widget.navigation.onBack();
    } else {
      widget.navigation.onProceed();
    }
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final result = _result;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appLeavingTitle,
              backLabel: l.commonActionBack,
              onBack: widget.navigation.onBack,
            ),
            Expanded(
              child: result == null
                  ? _Reasons(busy: _busy, onChoose: _choose)
                  : RetentionOfferView(
                      kind: result.offerKind,
                      offer: result.offer,
                      declineLabel: l.appLeavingContinue,
                      busy: _busy,
                      onAccept: () => unawaited(_answer(accept: true)),
                      onDecline: () => unawaited(_answer(accept: false)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Reasons extends StatelessWidget {
  const _Reasons({required this.busy, required this.onChoose});

  final bool busy;
  final Future<void> Function(CancelReason) onChoose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final reasons = <(CancelReason, OmeoIcons, String)>[
      (CancelReason.tooExpensive, OmeoIcons.tag, l.appLeavingReasonPrice),
      (CancelReason.notUsed, OmeoIcons.hourglass, l.appLeavingReasonNotUsed),
      (CancelReason.scanWrong, OmeoIcons.scan, l.appLeavingReasonScan),
      (CancelReason.goalReached, OmeoIcons.trophy, l.appLeavingReasonGoal),
      (CancelReason.other, OmeoIcons.moreH, l.appLeavingReasonOther),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
      children: [
        Semantics(
          header: true,
          child: Text(l.appLeavingQuestion, style: text.headlineSmall),
        ),
        const SizedBox(height: OmeoTokens.space2),
        Text(l.appLeavingQuestionHint, style: text.bodyMedium),
        const SizedBox(height: OmeoTokens.space4),
        for (final (reason, icon, label) in reasons)
          OmeoListTile(
            icon: icon,
            iconTone: OmeoTone.neutral,
            title: label,
            onTap: busy ? null : () => unawaited(onChoose(reason)),
          ),
        if (busy) const Center(child: OmeoSpinner()),
      ],
    );
  }
}

/// Titre d'une offre de rétention ou de reconquête.
String retentionOfferHeadline(
  AppLocalizations l,
  RetentionOfferKind kind,
  RetentionOfferOffer offer,
) => switch (kind) {
  RetentionOfferKind.discount => l.appLeavingOfferDiscount(
    '${offer.percent ?? 0}',
    offer.months ?? 1,
  ),
  RetentionOfferKind.pause => l.appLeavingOfferPause(offer.months ?? 1),
  RetentionOfferKind.freeDays => l.appLeavingOfferFreeDays(offer.days ?? 0),
  RetentionOfferKind.program => l.appLeavingOfferProgram,
  RetentionOfferKind.none => '',
};

/// Offre présentée en carte, avec « J'en profite » et un refus libellé
/// selon le parcours.
class RetentionOfferView extends StatelessWidget {
  const RetentionOfferView({
    required this.kind,
    required this.offer,
    required this.declineLabel,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
    super.key,
  });

  final RetentionOfferKind kind;
  final RetentionOfferOffer offer;
  final String declineLabel;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
      children: [
        OmeoCard(
          variant: OmeoCardVariant.green,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BadgeIcon(
                OmeoIcons.gift,
                tone: OmeoTone.glass,
                size: BadgeSize.large,
              ),
              const SizedBox(height: OmeoTokens.space4),
              Semantics(
                header: true,
                child: Text(
                  retentionOfferHeadline(l, kind, offer),
                  style: text.headlineMedium?.copyWith(color: t.onPrimary),
                ),
              ),
              const SizedBox(height: OmeoTokens.space2),
              Text(
                l.appLeavingOfferBody,
                style: text.bodyMedium?.copyWith(color: t.onPrimary),
              ),
            ],
          ),
        ),
        const SizedBox(height: OmeoTokens.space6),
        OmeoButton(
          label: l.appLeavingAccept,
          icon: OmeoIcons.gift,
          loading: busy,
          onPressed: busy ? null : onAccept,
        ),
        const SizedBox(height: OmeoTokens.space3),
        OmeoButton(
          label: declineLabel,
          variant: OmeoButtonVariant.ghost,
          onPressed: busy ? null : onDecline,
        ),
      ],
    );
  }
}

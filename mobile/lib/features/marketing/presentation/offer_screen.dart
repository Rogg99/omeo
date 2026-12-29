import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/marketing/data/marketing_repository.dart';
import 'package:omeo/features/marketing/presentation/before_leaving_screen.dart';
import 'package:omeo_api/omeo_api.dart'
    show RetentionOffer, RetentionOfferKind, RetentionOfferStatusEnum;
import 'package:omeo_client/api_failure.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// Offre en cours (`omeo://subscription/offer`), proposée par une
/// notification de reconquête ou restée en attente après « Avant de partir ».
class OfferScreen extends ConsumerStatefulWidget {
  const OfferScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  ConsumerState<OfferScreen> createState() => _OfferScreenState();
}

class _OfferScreenState extends ConsumerState<OfferScreen> {
  bool _busy = false;

  Future<void> _answer(RetentionOffer offer, {required bool accept}) async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(marketingRepositoryProvider)
          .answerOffer(offer.id, accept: accept);
      if (accept) {
        messenger.showSnackBar(SnackBar(content: Text(l.appLeavingAccepted)));
      }
      widget.onBack();
    } on ApiFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final offer = ref.watch(currentOfferProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appOfferTitle,
              backLabel: l.commonActionBack,
              onBack: widget.onBack,
            ),
            Expanded(
              child: switch (offer) {
                AsyncValue(:final value?)
                    when value.status == RetentionOfferStatusEnum.offered &&
                        value.offerKind != RetentionOfferKind.none =>
                  RetentionOfferView(
                    kind: value.offerKind,
                    offer: value.offer,
                    declineLabel: l.appOfferDecline,
                    busy: _busy,
                    onAccept: () => unawaited(_answer(value, accept: true)),
                    onDecline: () => unawaited(_answer(value, accept: false)),
                  ),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appOfferErrorTitle,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(currentOfferProvider),
                ),
                AsyncValue(hasValue: true) => EmptyState(
                  icon: OmeoIcons.gift,
                  title: l.appOfferNoneTitle,
                  message: l.appOfferNoneBody,
                ),
                _ => const Center(child: OmeoSpinner()),
              },
            ),
          ],
        ),
      ),
    );
  }
}

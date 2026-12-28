import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo_annot/app/failures.dart';
import 'package:omeo_annot/features/dishes/dish_widgets.dart';
import 'package:omeo_annot/features/reliability/reliability_widgets.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_client/api_failure.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/buttons.dart';
import 'package:omeo_ui/widgets/feedback.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/surfaces.dart';

/// Analyses en désaccord du pays du validateur (F8).
final FutureProvider<List<AnnotationDispute>> arbitrationProvider =
    FutureProvider.autoDispose<List<AnnotationDispute>>(
      (ref) => ref.watch(annotRepositoryProvider).arbitration(),
    );

/// Onglet Arbitrage : votes côte à côte, avec la fiabilité de chaque votant,
/// et un bouton « Retenir » par réponse votée.
class ArbitrationScreen extends ConsumerWidget {
  const ArbitrationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final disputes = ref.watch(arbitrationProvider);

    final content = switch (disputes) {
      AsyncData(:final value) when value.isEmpty => <Widget>[
        EmptyState(
          icon: OmeoIcons.checklist,
          title: l10n.annotArbitrationEmpty,
        ),
      ],
      AsyncData(:final value) => [
        for (final dispute in value)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _DisputeCard(
              key: ValueKey(dispute.analysisId),
              dispute: dispute,
            ),
          ),
      ],
      AsyncError(:final error) => [
        EmptyState(
          icon: OmeoIcons.wifiOff,
          title: failureMessage(l10n, error),
          actionLabel: l10n.annotHomeRefresh,
          onAction: () => ref.invalidate(arbitrationProvider),
        ),
      ],
      _ => [
        const Padding(
          padding: EdgeInsets.all(40),
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
    };

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => ref.refresh(arbitrationProvider.future),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            Text(l10n.annotArbitrationTitle, style: text.headlineMedium),
            const SizedBox(height: 4),
            Text(
              l10n.annotArbitrationSubtitle,
              style: text.bodyMedium?.copyWith(color: t.text2),
            ),
            const SizedBox(height: 20),
            ...content,
          ],
        ),
      ),
    );
  }
}

class _DisputeCard extends ConsumerStatefulWidget {
  const _DisputeCard({required this.dispute, super.key});

  final AnnotationDispute dispute;

  @override
  ConsumerState<_DisputeCard> createState() => _DisputeCardState();
}

class _DisputeCardState extends ConsumerState<_DisputeCard> {
  bool _busy = false;

  Future<void> _decide(AnnotationVote vote, String answer) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.annotArbitrationConfirmTitle(answer)),
        content: Text(l10n.annotArbitrationConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.annotArbitrationCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.annotArbitrationConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(annotRepositoryProvider)
          .decide(
            widget.dispute.analysisId,
            vote.unusable
                ? AnnotationDecisionInput(
                    decision: AnnotationDecisionInputDecisionEnum.unusable,
                  )
                : AnnotationDecisionInput(
                    decision: AnnotationDecisionInputDecisionEnum.dish,
                    dishKey: vote.dish!.key,
                  ),
          );
      if (!mounted) return;
      showOmeoToast(context, l10n.annotArbitrationDone, icon: OmeoIcons.check);
      ref.invalidate(arbitrationProvider);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() => _busy = false);
      showOmeoToast(context, failureMessage(l10n, failure));
      // 404 : déjà tranchée par un autre validateur.
      if (failure is ProblemFailure && failure.status == 404) {
        ref.invalidate(arbitrationProvider);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final dispute = widget.dispute;

    return OmeoCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: DishThumb(url: dispute.photoUrl),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.annotArbitrationAi(dispute.predicted.label),
                  style: text.titleMedium,
                ),
                Text(
                  l10n.annotDishesReviews(dispute.reviewsCount),
                  style: text.bodySmall?.copyWith(color: t.text2),
                ),
                const SizedBox(height: 12),
                for (final vote in dispute.votes)
                  _VoteRow(
                    vote: vote,
                    busy: _busy,
                    onPick: (answer) => _decide(vote, answer),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VoteRow extends StatelessWidget {
  const _VoteRow({
    required this.vote,
    required this.busy,
    required this.onPick,
  });

  final AnnotationVote vote;
  final bool busy;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final answer = vote.dish?.label ?? l10n.annotArbitrationUnusable;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$answer · ${l10n.annotArbitrationVotes(vote.count)}',
                  style: text.titleSmall,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final voter in vote.voters)
                      OmeoTag(
                        voter.reliabilityPercent == null
                            ? l10n.annotArbitrationVoterCalibrating
                            : '${voter.reliabilityPercent} %',
                        tone: tierTone(voter.tier),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OmeoButton(
            label: l10n.annotArbitrationPick,
            size: OmeoButtonSize.medium,
            expand: false,
            variant: OmeoButtonVariant.outline,
            onPressed: busy ? null : () => onPick(answer),
          ),
        ],
      ),
    );
  }
}

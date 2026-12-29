import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/app/failures.dart';
import 'package:omeo_annot/features/reliability/reliability_widgets.dart';
import 'package:omeo_annot/features/reliability/warning_banner.dart';
import 'package:omeo_annot/features/review/correction_sheet.dart';
import 'package:omeo_annot/features/review/ingredients_sheet.dart';
import 'package:omeo_annot/features/review/review_controller.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/buttons.dart';
import 'package:omeo_ui/widgets/feedback.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/surfaces.dart';

/// Série de cartes : une photo, une question, une réponse (proposition B).
class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key, this.dish});

  /// Clé du plat quand la série est lancée depuis son détail (F3).
  final String? dish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(reviewProvider(dish));
    final session = ref.watch(sessionProvider).value;
    final reliability = session is ReadyState
        ? session.annotator.reliability
        : null;

    // Toast « Avis envoyé · Annuler » tant que l'envoi peut être annulé ;
    // en fin de série, le palier et le score ont pu changer.
    ref
      ..listen(reviewProvider(dish).select((s) => s.finished), (_, finished) {
        if (!finished) return;
        unawaited(ref.read(sessionProvider.notifier).refresh());
        ref.invalidate(warningsProvider); // la série a pu en déclencher un
      })
      ..listen(reviewProvider(dish).select((s) => s.undoable), (_, undoable) {
        if (!context.mounted) return;
        if (undoable) {
          showOmeoToast(
            context,
            l10n.annotCardSent,
            icon: OmeoIcons.check,
            actionLabel: l10n.annotCardUndo,
            onAction: ref.read(reviewProvider(dish).notifier).undo,
          );
        } else {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        }
      });

    final Widget body;
    if (state.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (state.failure case final failure?) {
      body = _Message(
        text: failureMessage(l10n, failure),
        action: l10n.annotHomeRefresh,
        onAction: ref.read(reviewProvider(dish).notifier).load,
      );
    } else if (state.current case final card?) {
      body = _CardView(
        key: ValueKey(card.analysisId),
        card: card,
        dish: dish,
        position: state.index + 1,
        total: state.cards.length,
        upcoming: state.upcoming,
      );
    } else if (state.sent == 0) {
      body = _Message(
        text: l10n.annotHomeEmpty,
        action: l10n.annotDoneHome,
        onAction: () => context.pop(),
      );
    } else {
      body = _Done(sent: state.sent, dish: dish);
    }

    return Scaffold(
      appBar: AppBar(
        leading: TextButton(
          onPressed: () => context.pop(),
          child: Text(l10n.annotCardQuit),
        ),
        leadingWidth: 96,
        actions: [
          if (reliability != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: TierTag(reliability.tier),
            ),
        ],
        title: state.current == null
            ? null
            : Text(
                l10n.annotCardProgress(
                  '${state.index + 1}',
                  '${state.cards.length}',
                ),
              ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (reliability?.retrain case final retrain?)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: RetrainBanner(retrain),
              ),
            const WarningBanner(),
            if (state.unsent > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: OmeoBanner(
                  icon: OmeoIcons.wifiOff,
                  child: Text(l10n.annotOfflinePending(state.unsent)),
                ),
              ),
            _ControlFeedbackBar(
              feedback: state.feedback,
              seq: state.feedbackSeq,
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

enum _Choice { yes, no }

class _CardView extends ConsumerStatefulWidget {
  const _CardView({
    required this.card,
    required this.dish,
    required this.position,
    required this.total,
    this.upcoming = const [],
    super.key,
  });

  final AnnotationCard card;
  final String? dish;
  final int position;
  final int total;
  final List<AnnotationCard> upcoming;

  @override
  ConsumerState<_CardView> createState() => _CardViewState();
}

class _CardViewState extends ConsumerState<_CardView> {
  final _watch = Stopwatch()..start();
  _Choice? _choice;
  DishChoice? _correction;
  IngredientsChoice? _ingredients;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Toute la série se charge pendant que l'annotateur répond (F12) : une
    // coupure réseau en cours de série ne bloque pas les cartes suivantes.
    // Déjà en mémoire, une photo n'est pas retéléchargée.
    for (final card in widget.upcoming) {
      // Échec sans gravité : la photo sera retentée à l'affichage.
      precacheImage(
        NetworkImage(card.photoUrl),
        context,
        onError: (_, _) {},
      ).ignore();
    }
  }

  void _send(
    AnnotationVerdict verdict, {
    String? dishKey,
    AnnotationReviewInputUnusableReasonEnum? reason,
  }) {
    final names =
        verdict == AnnotationVerdict.confirm ||
        verdict == AnnotationVerdict.wrongDish;
    final ingredients = names ? _ingredients : null;
    unawaited(
      ref
          .read(reviewProvider(widget.dish).notifier)
          .submit(
            AnnotationReviewInput(
              verdict: verdict,
              correctedDishKey: dishKey,
              unusableReason: reason,
              durationMs: _watch.elapsedMilliseconds,
              items: ingredients?.items
                  .map(
                    (i) => AnnotationReviewInputItemsInner(
                      foodId: i.foodId,
                      grams: i.grams < 1 ? 1 : i.grams,
                    ),
                  )
                  .toList(),
              portion: ingredients?.portion,
            ),
          ),
    );
  }

  Future<void> _pickNo() async {
    final picked = await showCorrectionSheet(context, widget.card);
    if (!mounted || picked == null) return;
    setState(() {
      _choice = _Choice.no;
      _correction = picked;
    });
  }

  Future<void> _unusable() async {
    final l10n = AppLocalizations.of(context);
    final reason = await showOmeoSheet<AnnotationReviewInputUnusableReasonEnum>(
      context: context,
      title: l10n.annotUnusableTitle,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (value, label) in [
            (
              AnnotationReviewInputUnusableReasonEnum.blurry,
              l10n.annotUnusableBlurry,
            ),
            (
              AnnotationReviewInputUnusableReasonEnum.noFood,
              l10n.annotUnusableNoFood,
            ),
            (
              AnnotationReviewInputUnusableReasonEnum.ambiguous,
              l10n.annotUnusableAmbiguous,
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OmeoButton(
                label: label,
                variant: OmeoButtonVariant.outline,
                onPressed: () => Navigator.of(context).pop(value),
              ),
            ),
        ],
      ),
    );
    if (reason != null) _send(AnnotationVerdict.unusable, reason: reason);
  }

  void _validate() => switch (_choice) {
    _Choice.yes => _send(AnnotationVerdict.confirm),
    _Choice.no => _send(AnnotationVerdict.wrongDish, dishKey: _correction?.key),
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final predicted = widget.card.predicted;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        _Photo(url: widget.card.photoUrl, label: predicted.label),
        const SizedBox(height: 16),
        Text(
          l10n.annotCardQuestionLabel.toUpperCase(),
          style: text.labelMedium?.copyWith(color: t.text2),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.annotCardQuestion(predicted.label),
          style: text.headlineSmall,
        ),
        const SizedBox(height: 2),
        Text(
          l10n.annotCardConfidence('${predicted.confidencePercent}'),
          style: text.bodySmall?.copyWith(color: t.text2),
        ),
        const SizedBox(height: 16),
        _Option(
          label: l10n.annotCardYes,
          selected: _choice == _Choice.yes,
          onTap: () => setState(() {
            _choice = _Choice.yes;
            _correction = null;
          }),
        ),
        const SizedBox(height: 10),
        _Option(
          label: _correction == null
              ? l10n.annotCardNo
              : '${l10n.annotCardNo} · ${_correction!.label}',
          selected: _choice == _Choice.no,
          onTap: _pickNo,
        ),
        if (_choice != null) ...[
          const SizedBox(height: 10),
          OmeoButton(
            label: switch (_ingredients) {
              final chosen? => l10n.annotIngredientsSummary(
                chosen.items.length,
                portionLabel(l10n, chosen.portion),
              ),
              null => l10n.annotIngredientsOpen,
            },
            variant: OmeoButtonVariant.outline,
            size: OmeoButtonSize.medium,
            icon: OmeoIcons.sliders,
            onPressed: () async {
              final picked = await showIngredientsSheet(
                context,
                card: widget.card,
                initial: _ingredients,
              );
              if (mounted && picked != null) {
                setState(() => _ingredients = picked);
              }
            },
          ),
        ],
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OmeoButton(
                label: l10n.annotCardSkip,
                variant: OmeoButtonVariant.ghost,
                size: OmeoButtonSize.medium,
                onPressed: () => _send(AnnotationVerdict.skip),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OmeoButton(
                label: l10n.annotCardUnusable,
                variant: OmeoButtonVariant.ghost,
                size: OmeoButtonSize.medium,
                onPressed: _unusable,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        OmeoButton(
          label: l10n.annotCardSubmit,
          trailingIcon: OmeoIcons.arrowR,
          onPressed: _choice == null ? null : _validate,
        ),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: ColoredBox(
          color: t.contrast,
          child: Stack(
            fit: StackFit.expand,
            children: [
              InteractiveViewer(
                maxScale: 4,
                child: Image.network(
                  url,
                  fit: BoxFit.cover,
                  semanticLabel: label,
                  loadingBuilder: (_, child, progress) => progress == null
                      ? child
                      : const Center(child: CircularProgressIndicator()),
                  errorBuilder: (_, _, _) => Center(
                    child: Text(
                      l10n.annotCardPhotoError,
                      style: TextStyle(color: t.onContrast),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 10,
                bottom: 10,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.contrast.withValues(alpha: .6),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        l10n.annotCardZoomHint,
                        style: TextStyle(color: t.onContrast, fontSize: 12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Réponse sélectionnable : bordure verte et coche une fois choisie.
class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.omeo;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? t.primarySoft : t.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? t.primary : t.lineStrong,
            width: selected ? 2 : 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: selected ? t.primaryText : t.text,
                      ),
                    ),
                  ),
                  if (selected) OmeoIcon(OmeoIcons.check, color: t.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Done extends ConsumerWidget {
  const _Done({required this.sent, required this.dish});

  final int sent;
  final String? dish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: BadgeIcon(OmeoIcons.trophy)),
          const SizedBox(height: 16),
          Text(
            l10n.annotDoneTitle,
            style: text.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(l10n.annotDoneBody(sent), textAlign: TextAlign.center),
          const SizedBox(height: 28),
          OmeoButton(
            label: l10n.annotDoneAgain,
            onPressed: ref.read(reviewProvider(dish).notifier).load,
          ),
          const SizedBox(height: 10),
          OmeoButton(
            label: l10n.annotDoneHome,
            variant: OmeoButtonVariant.outline,
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}

/// Retour immédiat sur une photo de contrôle (F14) : visible quelques
/// secondes, puis replié. Ne remplace pas le toast « Annuler ».
class _ControlFeedbackBar extends StatefulWidget {
  const _ControlFeedbackBar({required this.feedback, required this.seq});

  final AnnotationReviewControl? feedback;
  final int seq;

  @override
  State<_ControlFeedbackBar> createState() => _ControlFeedbackBarState();
}

class _ControlFeedbackBarState extends State<_ControlFeedbackBar> {
  static const _visibleFor = Duration(seconds: 4);

  Timer? _timer;
  bool _visible = false;

  @override
  void didUpdateWidget(_ControlFeedbackBar old) {
    super.didUpdateWidget(old);
    if (widget.seq != old.seq && widget.feedback != null) {
      _timer?.cancel();
      _visible = true;
      _timer = Timer(_visibleFor, () {
        if (mounted) setState(() => _visible = false);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final feedback = widget.feedback;
    Widget? bar;
    if (_visible && feedback != null) {
      final message = feedback.correct
          ? l10n.annotControlCorrect
          : switch (feedback.expected) {
              final expected? => l10n.annotControlWrong(expected.label),
              null => l10n.annotControlWrongUnusable,
            };
      bar = Padding(
        key: ValueKey(widget.seq),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: OmeoBanner(
          icon: feedback.correct ? OmeoIcons.check : OmeoIcons.x,
          tone: feedback.correct ? OmeoTone.primary : OmeoTone.danger,
          child: Text(message),
        ),
      );
    }
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: bar ?? const SizedBox(width: double.infinity),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.text,
    required this.action,
    required this.onAction,
  });

  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(text, textAlign: TextAlign.center),
        const SizedBox(height: 20),
        OmeoButton(
          label: action,
          variant: OmeoButtonVariant.outline,
          onPressed: onAction,
        ),
      ],
    ),
  );
}

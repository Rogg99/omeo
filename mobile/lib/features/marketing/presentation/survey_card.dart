import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/marketing/data/marketing_repository.dart';
import 'package:omeo_client/api_failure.dart';
import 'package:omeo_ui/theme/tokens.g.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// « Recommanderais-tu Omeo ? » de 0 à 10, avec un commentaire facultatif.
class SurveyCard extends ConsumerStatefulWidget {
  const SurveyCard({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  ConsumerState<SurveyCard> createState() => _SurveyCardState();
}

class _SurveyCardState extends ConsumerState<SurveyCard> {
  final _comment = TextEditingController();
  int? _score;
  bool _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final score = _score;
    if (score == null || _busy) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final comment = _comment.text.trim();
      await ref
          .read(marketingRepositoryProvider)
          .answerSurvey(score, comment: comment.isEmpty ? null : comment);
      messenger.showSnackBar(SnackBar(content: Text(l.appSurveyThanks)));
      widget.onDone();
    } on ApiFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return OmeoCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(l.appSurveyQuestion, style: text.titleMedium),
          ),
          const SizedBox(height: OmeoTokens.space3),
          Wrap(
            spacing: OmeoTokens.space2,
            runSpacing: OmeoTokens.space2,
            children: [
              for (var i = 0; i <= 10; i++)
                ChoiceChip(
                  label: Text('$i'),
                  selected: _score == i,
                  onSelected: _busy ? null : (_) => setState(() => _score = i),
                ),
            ],
          ),
          const SizedBox(height: OmeoTokens.space2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l.appSurveyLow, style: text.bodySmall),
              Text(l.appSurveyHigh, style: text.bodySmall),
            ],
          ),
          const SizedBox(height: OmeoTokens.space4),
          TextField(
            controller: _comment,
            maxLength: 1000,
            maxLines: 3,
            decoration: InputDecoration(hintText: l.appSurveyCommentHint),
          ),
          const SizedBox(height: OmeoTokens.space3),
          OmeoButton(
            label: l.appSurveySend,
            loading: _busy,
            onPressed: _score == null || _busy
                ? null
                : () => unawaited(_send()),
          ),
        ],
      ),
    );
  }
}

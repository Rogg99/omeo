import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' show AnnotatorSuspendedReasonEnum;
import 'package:omeo_ui/widgets/buttons.dart';
import 'package:omeo_ui/widgets/feedback.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';

/// Écran bloquant d'un compte suspendu (🔴, F14) : la file est fermée
/// jusqu'à l'examen de l'équipe.
class SuspendedScreen extends ConsumerWidget {
  const SuspendedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).value;
    final reason = session is ReadyState
        ? session.annotator.suspendedReason
        : null;
    final message = switch (reason) {
      AnnotatorSuspendedReasonEnum.anomaly => l10n.annotSuspendedReasonAnomaly,
      AnnotatorSuspendedReasonEnum.reliability =>
        l10n.annotSuspendedReasonReliability,
      AnnotatorSuspendedReasonEnum.team => l10n.annotSuspendedReasonTeam,
      _ => l10n.annotSuspendedBody,
    };
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                EmptyState(
                  icon: OmeoIcons.ban,
                  title: l10n.annotSuspendedTitle,
                  message: message,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 16),
                  child: Text(
                    l10n.annotSuspendedContact,
                    textAlign: TextAlign.center,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: OmeoButton(
                    label: l10n.annotSuspendedLogout,
                    variant: OmeoButtonVariant.outline,
                    icon: OmeoIcons.logout,
                    onPressed: () =>
                        ref.read(sessionProvider.notifier).logout(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

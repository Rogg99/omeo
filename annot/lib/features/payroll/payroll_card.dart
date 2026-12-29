import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:omeo_annot/features/payroll/payout_screen.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/lists.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/surfaces.dart';

final FutureProvider<AnnotatorPayroll> payrollProvider =
    FutureProvider.autoDispose<AnnotatorPayroll>(
      (ref) => ref.watch(annotRepositoryProvider).payroll(),
    );

/// Centimes de dollar affichés dans la langue de l'app (« 2,74 USD »).
String formatUsd(BuildContext context, int cents) => NumberFormat.currency(
  locale: Localizations.localeOf(context).toLanguageTag(),
  name: 'USD',
  symbol: 'USD',
  decimalDigits: 2,
).format(cents / 100);

String statementStatus(AppLocalizations l10n, PayrollStatementStatus status) =>
    switch (status) {
      PayrollStatementStatus.toPay => l10n.annotPayrollStatusToPay,
      PayrollStatementStatus.belowMinimum =>
        l10n.annotPayrollStatusBelowMinimum,
      PayrollStatementStatus.frozen => l10n.annotPayrollStatusFrozen,
      PayrollStatementStatus.empty => l10n.annotPayrollStatusEmpty,
      PayrollStatementStatus.paid => l10n.annotPayrollStatusPaid,
    };

/// Gains (F15) : semaine en cours, avis en attente et non comptés, cumul
/// sous le minimum, relevés, et coordonnées mobile money enregistrées.
class PayrollCard extends ConsumerWidget {
  const PayrollCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payroll = ref.watch(payrollProvider).value;
    if (payroll == null) return const SizedBox.shrink();
    final method = ref.watch(payoutMethodProvider).value;
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final week = payroll.week;
    String usd(int cents) => formatUsd(context, cents);
    String day(DateTime value) => DateFormat.MMMd(locale).format(value);

    Widget line(OmeoIcons icon, String label) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          OmeoIcon(icon, size: 18, color: t.text2),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: text.bodyMedium)),
        ],
      ),
    );

    return OmeoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.annotPayrollTitle, style: text.titleMedium),
          const SizedBox(height: 10),
          Text(
            l10n.annotPayrollWeek('${week.correct}', usd(week.earnedCents)),
            style: text.titleSmall,
          ),
          line(OmeoIcons.hourglass, l10n.annotPayrollPending(week.pending)),
          line(OmeoIcons.minus, l10n.annotPayrollNotCounted(week.notCounted)),
          if (payroll.carriedCents > 0)
            line(
              OmeoIcons.receipt,
              l10n.annotPayrollCarried(
                usd(payroll.carriedCents),
                usd(payroll.minPayoutCents),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            l10n.annotPayrollRule(usd(payroll.rateCents)),
            style: text.bodySmall?.copyWith(color: t.text2),
          ),
          if (method != null && method.verified) ...[
            const SizedBox(height: 12),
            OmeoListTile(
              icon: OmeoIcons.phone,
              title: l10n.annotPayoutRow(
                operatorName(method.operator_),
                method.phoneMasked ?? '',
              ),
              trailing: Text(l10n.annotPayoutEdit),
              onTap: () => context.push('/payout'),
            ),
          ],
          const SizedBox(height: 16),
          Text(l10n.annotPayrollHistory, style: text.titleSmall),
          const SizedBox(height: 6),
          if (payroll.statements.isEmpty)
            Text(
              l10n.annotPayrollEmpty,
              style: text.bodySmall?.copyWith(color: t.text2),
            )
          else
            for (final statement in payroll.statements)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.annotPayrollStatement(
                          day(statement.weekStart),
                          day(statement.weekEnd),
                          '${statement.correctCount}',
                          usd(statement.totalCents),
                        ),
                        style: text.bodySmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    OmeoTag(
                      statementStatus(l10n, statement.status),
                      tone: switch (statement.status) {
                        PayrollStatementStatus.toPay => OmeoTone.primary,
                        PayrollStatementStatus.frozen => OmeoTone.danger,
                        PayrollStatementStatus.paid => OmeoTone.info,
                        _ => OmeoTone.neutral,
                      },
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

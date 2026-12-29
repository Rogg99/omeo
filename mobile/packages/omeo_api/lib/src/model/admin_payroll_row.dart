//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/admin_payroll_row_all_of_annotator.dart';
import 'package:omeo_api/src/model/admin_payroll_statement_all_of_payment.dart';
import 'package:omeo_api/src/model/payroll_statement_status.dart';
import 'package:omeo_api/src/model/admin_payout_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_payroll_row.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminPayrollRow {
  /// Returns a new [AdminPayrollRow] instance.
  AdminPayrollRow({
    required this.weekStart,

    required this.weekEnd,

    required this.correctCount,

    required this.earnedCents,

    required this.carriedInCents,

    required this.adjustmentCents,

    required this.totalCents,

    required this.status,

    required this.id,

    required this.overCap,

    required this.payoutChanged,

    required this.payment,

    required this.cancelledPayments,

    required this.annotator,

    required this.payout,
  });

  @JsonKey(name: r'week_start', required: true, includeIfNull: false)
  final DateTime weekStart;

  @JsonKey(name: r'week_end', required: true, includeIfNull: false)
  final DateTime weekEnd;

  // minimum: 0
  @JsonKey(name: r'correct_count', required: true, includeIfNull: false)
  final int correctCount;

  // minimum: 0
  @JsonKey(name: r'earned_cents', required: true, includeIfNull: false)
  final int earnedCents;

  /// Cumul sous le minimum repris de la semaine précédente
  // minimum: 0
  @JsonKey(name: r'carried_in_cents', required: true, includeIfNull: false)
  final int carriedInCents;

  /// Régularisation visible (fraude, erreur)
  @JsonKey(name: r'adjustment_cents', required: true, includeIfNull: false)
  final int adjustmentCents;

  // minimum: 0
  @JsonKey(name: r'total_cents', required: true, includeIfNull: false)
  final int totalCents;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final PayrollStatementStatus status;

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'over_cap', required: true, includeIfNull: false)
  final bool overCap;

  @JsonKey(name: r'payout_changed', required: true, includeIfNull: false)
  final bool payoutChanged;

  @JsonKey(name: r'payment', required: true, includeIfNull: true)
  final AdminPayrollStatementAllOfPayment? payment;

  @JsonKey(name: r'cancelled_payments', required: true, includeIfNull: false)
  final int cancelledPayments;

  @JsonKey(name: r'annotator', required: true, includeIfNull: false)
  final AdminPayrollRowAllOfAnnotator annotator;

  @JsonKey(name: r'payout', required: true, includeIfNull: true)
  final AdminPayoutSummary? payout;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminPayrollRow &&
          other.weekStart == weekStart &&
          other.weekEnd == weekEnd &&
          other.correctCount == correctCount &&
          other.earnedCents == earnedCents &&
          other.carriedInCents == carriedInCents &&
          other.adjustmentCents == adjustmentCents &&
          other.totalCents == totalCents &&
          other.status == status &&
          other.id == id &&
          other.overCap == overCap &&
          other.payoutChanged == payoutChanged &&
          other.payment == payment &&
          other.cancelledPayments == cancelledPayments &&
          other.annotator == annotator &&
          other.payout == payout;

  @override
  int get hashCode =>
      weekStart.hashCode +
      weekEnd.hashCode +
      correctCount.hashCode +
      earnedCents.hashCode +
      carriedInCents.hashCode +
      adjustmentCents.hashCode +
      totalCents.hashCode +
      status.hashCode +
      id.hashCode +
      overCap.hashCode +
      payoutChanged.hashCode +
      (payment == null ? 0 : payment.hashCode) +
      cancelledPayments.hashCode +
      annotator.hashCode +
      (payout == null ? 0 : payout.hashCode);

  factory AdminPayrollRow.fromJson(Map<String, dynamic> json) =>
      _$AdminPayrollRowFromJson(json);

  Map<String, dynamic> toJson() => _$AdminPayrollRowToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

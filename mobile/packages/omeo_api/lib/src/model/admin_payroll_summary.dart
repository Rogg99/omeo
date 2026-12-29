//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_payroll_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminPayrollSummary {
  /// Returns a new [AdminPayrollSummary] instance.
  AdminPayrollSummary({
    required this.weekStart,

    required this.weekEnd,

    required this.toPayCents,

    required this.paidCents,

    required this.counts,

    required this.reportSentAt,
  });

  @JsonKey(name: r'week_start', required: true, includeIfNull: false)
  final DateTime weekStart;

  @JsonKey(name: r'week_end', required: true, includeIfNull: false)
  final DateTime weekEnd;

  @JsonKey(name: r'to_pay_cents', required: true, includeIfNull: false)
  final int toPayCents;

  @JsonKey(name: r'paid_cents', required: true, includeIfNull: false)
  final int paidCents;

  /// Nombre de relevés par statut
  @JsonKey(name: r'counts', required: true, includeIfNull: false)
  final Map<String, int> counts;

  @JsonKey(name: r'report_sent_at', required: true, includeIfNull: true)
  final DateTime? reportSentAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminPayrollSummary &&
          other.weekStart == weekStart &&
          other.weekEnd == weekEnd &&
          other.toPayCents == toPayCents &&
          other.paidCents == paidCents &&
          other.counts == counts &&
          other.reportSentAt == reportSentAt;

  @override
  int get hashCode =>
      weekStart.hashCode +
      weekEnd.hashCode +
      toPayCents.hashCode +
      paidCents.hashCode +
      counts.hashCode +
      (reportSentAt == null ? 0 : reportSentAt.hashCode);

  factory AdminPayrollSummary.fromJson(Map<String, dynamic> json) =>
      _$AdminPayrollSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$AdminPayrollSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

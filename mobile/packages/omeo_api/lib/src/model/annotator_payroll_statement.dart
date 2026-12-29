//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/payroll_statement_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_payroll_statement.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorPayrollStatement {
  /// Returns a new [AnnotatorPayrollStatement] instance.
  AnnotatorPayrollStatement({
    required this.weekStart,

    required this.weekEnd,

    required this.correctCount,

    required this.earnedCents,

    required this.carriedInCents,

    required this.adjustmentCents,

    required this.totalCents,

    required this.status,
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorPayrollStatement &&
          other.weekStart == weekStart &&
          other.weekEnd == weekEnd &&
          other.correctCount == correctCount &&
          other.earnedCents == earnedCents &&
          other.carriedInCents == carriedInCents &&
          other.adjustmentCents == adjustmentCents &&
          other.totalCents == totalCents &&
          other.status == status;

  @override
  int get hashCode =>
      weekStart.hashCode +
      weekEnd.hashCode +
      correctCount.hashCode +
      earnedCents.hashCode +
      carriedInCents.hashCode +
      adjustmentCents.hashCode +
      totalCents.hashCode +
      status.hashCode;

  factory AnnotatorPayrollStatement.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorPayrollStatementFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorPayrollStatementToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

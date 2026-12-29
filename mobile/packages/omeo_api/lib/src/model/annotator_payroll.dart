//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_payroll_week.dart';
import 'package:omeo_api/src/model/annotator_payroll_statement.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_payroll.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorPayroll {
  /// Returns a new [AnnotatorPayroll] instance.
  AnnotatorPayroll({
    required this.currency,

    required this.rateCents,

    required this.minPayoutCents,

    required this.week,

    required this.carriedCents,

    required this.statements,
  });

  @JsonKey(name: r'currency', required: true, includeIfNull: false)
  final AnnotatorPayrollCurrencyEnum currency;

  // minimum: 0
  @JsonKey(name: r'rate_cents', required: true, includeIfNull: false)
  final int rateCents;

  // minimum: 0
  @JsonKey(name: r'min_payout_cents', required: true, includeIfNull: false)
  final int minPayoutCents;

  @JsonKey(name: r'week', required: true, includeIfNull: false)
  final AnnotatorPayrollWeek week;

  // minimum: 0
  @JsonKey(name: r'carried_cents', required: true, includeIfNull: false)
  final int carriedCents;

  /// 12 derniers relevés, du plus récent au plus ancien
  @JsonKey(name: r'statements', required: true, includeIfNull: false)
  final List<AnnotatorPayrollStatement> statements;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorPayroll &&
          other.currency == currency &&
          other.rateCents == rateCents &&
          other.minPayoutCents == minPayoutCents &&
          other.week == week &&
          other.carriedCents == carriedCents &&
          other.statements == statements;

  @override
  int get hashCode =>
      currency.hashCode +
      rateCents.hashCode +
      minPayoutCents.hashCode +
      week.hashCode +
      carriedCents.hashCode +
      statements.hashCode;

  factory AnnotatorPayroll.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorPayrollFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorPayrollToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AnnotatorPayrollCurrencyEnum {
  @JsonValue(r'USD')
  USD(r'USD');

  const AnnotatorPayrollCurrencyEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

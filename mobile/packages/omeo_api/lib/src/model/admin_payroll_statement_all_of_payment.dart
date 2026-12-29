//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_payroll_statement_all_of_payment.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminPayrollStatementAllOfPayment {
  /// Returns a new [AdminPayrollStatementAllOfPayment] instance.
  AdminPayrollStatementAllOfPayment({
    required this.reference,

    required this.paidOn,

    required this.recordedAt,

    required this.recordedBy,
  });

  @JsonKey(name: r'reference', required: true, includeIfNull: false)
  final String reference;

  @JsonKey(name: r'paid_on', required: true, includeIfNull: false)
  final DateTime paidOn;

  @JsonKey(name: r'recorded_at', required: true, includeIfNull: false)
  final DateTime recordedAt;

  @JsonKey(name: r'recorded_by', required: true, includeIfNull: false)
  final String recordedBy;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminPayrollStatementAllOfPayment &&
          other.reference == reference &&
          other.paidOn == paidOn &&
          other.recordedAt == recordedAt &&
          other.recordedBy == recordedBy;

  @override
  int get hashCode =>
      reference.hashCode +
      paidOn.hashCode +
      recordedAt.hashCode +
      recordedBy.hashCode;

  factory AdminPayrollStatementAllOfPayment.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminPayrollStatementAllOfPaymentFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminPayrollStatementAllOfPaymentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

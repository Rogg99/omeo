//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_cancel_payroll_paid_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminCancelPayrollPaidRequest {
  /// Returns a new [AdminCancelPayrollPaidRequest] instance.
  AdminCancelPayrollPaidRequest({required this.reason});

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminCancelPayrollPaidRequest && other.reason == reason;

  @override
  int get hashCode => reason.hashCode;

  factory AdminCancelPayrollPaidRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminCancelPayrollPaidRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdminCancelPayrollPaidRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

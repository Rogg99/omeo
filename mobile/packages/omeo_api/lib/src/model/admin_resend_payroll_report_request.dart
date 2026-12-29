//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_resend_payroll_report_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminResendPayrollReportRequest {
  /// Returns a new [AdminResendPayrollReportRequest] instance.
  AdminResendPayrollReportRequest({required this.week});

  @JsonKey(name: r'week', required: true, includeIfNull: false)
  final DateTime week;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminResendPayrollReportRequest && other.week == week;

  @override
  int get hashCode => week.hashCode;

  factory AdminResendPayrollReportRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminResendPayrollReportRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminResendPayrollReportRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

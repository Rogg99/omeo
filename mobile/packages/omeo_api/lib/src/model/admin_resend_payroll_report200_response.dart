//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_resend_payroll_report200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminResendPayrollReport200Response {
  /// Returns a new [AdminResendPayrollReport200Response] instance.
  AdminResendPayrollReport200Response({required this.sent});

  @JsonKey(name: r'sent', required: true, includeIfNull: false)
  final bool sent;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminResendPayrollReport200Response && other.sent == sent;

  @override
  int get hashCode => sent.hashCode;

  factory AdminResendPayrollReport200Response.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminResendPayrollReport200ResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminResendPayrollReport200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

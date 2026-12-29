//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_get_payroll_proof200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminGetPayrollProof200Response {
  /// Returns a new [AdminGetPayrollProof200Response] instance.
  AdminGetPayrollProof200Response({required this.url, required this.expiresIn});

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(name: r'expires_in', required: true, includeIfNull: false)
  final int expiresIn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminGetPayrollProof200Response &&
          other.url == url &&
          other.expiresIn == expiresIn;

  @override
  int get hashCode => url.hashCode + expiresIn.hashCode;

  factory AdminGetPayrollProof200Response.fromJson(Map<String, dynamic> json) =>
      _$AdminGetPayrollProof200ResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminGetPayrollProof200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_decide_beta_tester_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDecideBetaTesterRequest {
  /// Returns a new [AdminDecideBetaTesterRequest] instance.
  AdminDecideBetaTesterRequest({required this.decision});

  @JsonKey(name: r'decision', required: true, includeIfNull: false)
  final AdminDecideBetaTesterRequestDecisionEnum decision;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDecideBetaTesterRequest && other.decision == decision;

  @override
  int get hashCode => decision.hashCode;

  factory AdminDecideBetaTesterRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminDecideBetaTesterRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDecideBetaTesterRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminDecideBetaTesterRequestDecisionEnum {
  @JsonValue(r'approve')
  approve(r'approve'),
  @JsonValue(r'reject')
  reject(r'reject');

  const AdminDecideBetaTesterRequestDecisionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

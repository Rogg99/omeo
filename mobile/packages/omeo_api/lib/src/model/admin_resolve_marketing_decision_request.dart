//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_resolve_marketing_decision_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminResolveMarketingDecisionRequest {
  /// Returns a new [AdminResolveMarketingDecisionRequest] instance.
  AdminResolveMarketingDecisionRequest({required this.decision});

  @JsonKey(name: r'decision', required: true, includeIfNull: false)
  final AdminResolveMarketingDecisionRequestDecisionEnum decision;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminResolveMarketingDecisionRequest &&
          other.decision == decision;

  @override
  int get hashCode => decision.hashCode;

  factory AdminResolveMarketingDecisionRequest.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminResolveMarketingDecisionRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminResolveMarketingDecisionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminResolveMarketingDecisionRequestDecisionEnum {
  @JsonValue(r'approve')
  approve(r'approve'),
  @JsonValue(r'refuse')
  refuse(r'refuse');

  const AdminResolveMarketingDecisionRequestDecisionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

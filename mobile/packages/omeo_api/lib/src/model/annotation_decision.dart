//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_decision.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationDecision {
  /// Returns a new [AnnotationDecision] instance.
  AnnotationDecision({
    required this.analysisId,

    required this.status,

    required this.verdictKey,
  });

  @JsonKey(name: r'analysis_id', required: true, includeIfNull: false)
  final String analysisId;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AnnotationDecisionStatusEnum status;

  @JsonKey(name: r'verdict_key', required: true, includeIfNull: true)
  final String? verdictKey;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationDecision &&
          other.analysisId == analysisId &&
          other.status == status &&
          other.verdictKey == verdictKey;

  @override
  int get hashCode =>
      analysisId.hashCode +
      status.hashCode +
      (verdictKey == null ? 0 : verdictKey.hashCode);

  factory AnnotationDecision.fromJson(Map<String, dynamic> json) =>
      _$AnnotationDecisionFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationDecisionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AnnotationDecisionStatusEnum {
  @JsonValue(r'verified')
  verified(r'verified'),
  @JsonValue(r'unusable')
  unusable(r'unusable');

  const AnnotationDecisionStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

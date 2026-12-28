//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_decision_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationDecisionInput {
  /// Returns a new [AnnotationDecisionInput] instance.
  AnnotationDecisionInput({required this.decision, this.dishKey});

  @JsonKey(name: r'decision', required: true, includeIfNull: false)
  final AnnotationDecisionInputDecisionEnum decision;

  /// Obligatoire avec `dish`
  @JsonKey(name: r'dish_key', required: false, includeIfNull: false)
  final String? dishKey;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationDecisionInput &&
          other.decision == decision &&
          other.dishKey == dishKey;

  @override
  int get hashCode => decision.hashCode + dishKey.hashCode;

  factory AnnotationDecisionInput.fromJson(Map<String, dynamic> json) =>
      _$AnnotationDecisionInputFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationDecisionInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AnnotationDecisionInputDecisionEnum {
  @JsonValue(r'dish')
  dish(r'dish'),
  @JsonValue(r'unusable')
  unusable(r'unusable');

  const AnnotationDecisionInputDecisionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

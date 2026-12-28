//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_dish_detail_rules_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationDishDetailRulesInner {
  /// Returns a new [AnnotationDishDetailRulesInner] instance.
  AnnotationDishDetailRulesInner({
    required this.correctKey,

    required this.correctLabel,

    required this.support,

    required this.agreementPercent,
  });

  @JsonKey(name: r'correct_key', required: true, includeIfNull: false)
  final String correctKey;

  @JsonKey(name: r'correct_label', required: true, includeIfNull: false)
  final String correctLabel;

  // minimum: 0
  @JsonKey(name: r'support', required: true, includeIfNull: false)
  final int support;

  // minimum: 0
  // maximum: 100
  @JsonKey(name: r'agreement_percent', required: true, includeIfNull: false)
  final int agreementPercent;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationDishDetailRulesInner &&
          other.correctKey == correctKey &&
          other.correctLabel == correctLabel &&
          other.support == support &&
          other.agreementPercent == agreementPercent;

  @override
  int get hashCode =>
      correctKey.hashCode +
      correctLabel.hashCode +
      support.hashCode +
      agreementPercent.hashCode;

  factory AnnotationDishDetailRulesInner.fromJson(Map<String, dynamic> json) =>
      _$AnnotationDishDetailRulesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationDishDetailRulesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_reliability_retrain.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorReliabilityRetrain {
  /// Returns a new [AnnotatorReliabilityRetrain] instance.
  AnnotatorReliabilityRetrain({required this.passed, required this.required_});

  // minimum: 0
  @JsonKey(name: r'passed', required: true, includeIfNull: false)
  final int passed;

  // minimum: 1
  @JsonKey(name: r'required', required: true, includeIfNull: false)
  final int required_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorReliabilityRetrain &&
          other.passed == passed &&
          other.required_ == required_;

  @override
  int get hashCode => passed.hashCode + required_.hashCode;

  factory AnnotatorReliabilityRetrain.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorReliabilityRetrainFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorReliabilityRetrainToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

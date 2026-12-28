//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_review_control_expected.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationReviewControlExpected {
  /// Returns a new [AnnotationReviewControlExpected] instance.
  AnnotationReviewControlExpected({required this.key, required this.label});

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationReviewControlExpected &&
          other.key == key &&
          other.label == label;

  @override
  int get hashCode => key.hashCode + label.hashCode;

  factory AnnotationReviewControlExpected.fromJson(Map<String, dynamic> json) =>
      _$AnnotationReviewControlExpectedFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AnnotationReviewControlExpectedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

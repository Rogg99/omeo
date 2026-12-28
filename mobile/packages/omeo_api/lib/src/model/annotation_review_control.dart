//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_review_control_expected.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_review_control.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationReviewControl {
  /// Returns a new [AnnotationReviewControl] instance.
  AnnotationReviewControl({required this.correct, required this.expected});

  @JsonKey(name: r'correct', required: true, includeIfNull: false)
  final bool correct;

  @JsonKey(name: r'expected', required: true, includeIfNull: true)
  final AnnotationReviewControlExpected? expected;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationReviewControl &&
          other.correct == correct &&
          other.expected == expected;

  @override
  int get hashCode =>
      correct.hashCode + (expected == null ? 0 : expected.hashCode);

  factory AnnotationReviewControl.fromJson(Map<String, dynamic> json) =>
      _$AnnotationReviewControlFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationReviewControlToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

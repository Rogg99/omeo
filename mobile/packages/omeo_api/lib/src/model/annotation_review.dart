//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_review_control.dart';
import 'package:omeo_api/src/model/annotation_verdict.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_review.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationReview {
  /// Returns a new [AnnotationReview] instance.
  AnnotationReview({
    required this.analysisId,

    required this.verdict,

    required this.correctedDishKey,

    this.control,
  });

  @JsonKey(name: r'analysis_id', required: true, includeIfNull: false)
  final String analysisId;

  @JsonKey(name: r'verdict', required: true, includeIfNull: false)
  final AnnotationVerdict verdict;

  @JsonKey(name: r'corrected_dish_key', required: true, includeIfNull: true)
  final String? correctedDishKey;

  @JsonKey(name: r'control', required: false, includeIfNull: false)
  final AnnotationReviewControl? control;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationReview &&
          other.analysisId == analysisId &&
          other.verdict == verdict &&
          other.correctedDishKey == correctedDishKey &&
          other.control == control;

  @override
  int get hashCode =>
      analysisId.hashCode +
      verdict.hashCode +
      (correctedDishKey == null ? 0 : correctedDishKey.hashCode) +
      (control == null ? 0 : control.hashCode);

  factory AnnotationReview.fromJson(Map<String, dynamic> json) =>
      _$AnnotationReviewFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationReviewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

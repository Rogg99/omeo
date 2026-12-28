//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_review_input_items_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationReviewInputItemsInner {
  /// Returns a new [AnnotationReviewInputItemsInner] instance.
  AnnotationReviewInputItemsInner({required this.foodId, required this.grams});

  @JsonKey(name: r'food_id', required: true, includeIfNull: false)
  final String foodId;

  // minimum: 1
  // maximum: 2000
  @JsonKey(name: r'grams', required: true, includeIfNull: false)
  final int grams;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationReviewInputItemsInner &&
          other.foodId == foodId &&
          other.grams == grams;

  @override
  int get hashCode => foodId.hashCode + grams.hashCode;

  factory AnnotationReviewInputItemsInner.fromJson(Map<String, dynamic> json) =>
      _$AnnotationReviewInputItemsInnerFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AnnotationReviewInputItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

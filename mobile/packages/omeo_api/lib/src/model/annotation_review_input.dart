//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_verdict.dart';
import 'package:omeo_api/src/model/annotation_review_input_items_inner.dart';
import 'package:omeo_api/src/model/annotation_portion.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_review_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationReviewInput {
  /// Returns a new [AnnotationReviewInput] instance.
  AnnotationReviewInput({
    required this.verdict,

    this.correctedDishKey,

    this.unusableReason,

    this.durationMs,

    this.items,

    this.portion,
  });

  @JsonKey(name: r'verdict', required: true, includeIfNull: false)
  final AnnotationVerdict verdict;

  @JsonKey(name: r'corrected_dish_key', required: false, includeIfNull: false)
  final String? correctedDishKey;

  @JsonKey(name: r'unusable_reason', required: false, includeIfNull: false)
  final AnnotationReviewInputUnusableReasonEnum? unusableReason;

  /// Temps passé sur la carte
  // minimum: 0
  // maximum: 3600000
  @JsonKey(name: r'duration_ms', required: false, includeIfNull: false)
  final int? durationMs;

  /// Ingrédients corrigés (F6), avec confirm ou wrong_dish ; aliments publiés, sans doublon (400 items.invalid)
  @JsonKey(name: r'items', required: false, includeIfNull: false)
  final List<AnnotationReviewInputItemsInner>? items;

  @JsonKey(name: r'portion', required: false, includeIfNull: false)
  final AnnotationPortion? portion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationReviewInput &&
          other.verdict == verdict &&
          other.correctedDishKey == correctedDishKey &&
          other.unusableReason == unusableReason &&
          other.durationMs == durationMs &&
          other.items == items &&
          other.portion == portion;

  @override
  int get hashCode =>
      verdict.hashCode +
      (correctedDishKey == null ? 0 : correctedDishKey.hashCode) +
      (unusableReason == null ? 0 : unusableReason.hashCode) +
      (durationMs == null ? 0 : durationMs.hashCode) +
      (items == null ? 0 : items.hashCode) +
      (portion == null ? 0 : portion.hashCode);

  factory AnnotationReviewInput.fromJson(Map<String, dynamic> json) =>
      _$AnnotationReviewInputFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationReviewInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AnnotationReviewInputUnusableReasonEnum {
  @JsonValue(r'blurry')
  blurry(r'blurry'),
  @JsonValue(r'no_food')
  noFood(r'no_food'),
  @JsonValue(r'ambiguous')
  ambiguous(r'ambiguous');

  const AnnotationReviewInputUnusableReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

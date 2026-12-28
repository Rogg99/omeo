//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_foods_items_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationFoodsItemsInner {
  /// Returns a new [AnnotationFoodsItemsInner] instance.
  AnnotationFoodsItemsInner({
    required this.foodId,

    required this.label,

    required this.category,

    required this.grams,
  });

  @JsonKey(name: r'food_id', required: true, includeIfNull: false)
  final String foodId;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'category', required: true, includeIfNull: false)
  final String category;

  /// Masse proposée par défaut
  // minimum: 0
  @JsonKey(name: r'grams', required: true, includeIfNull: false)
  final int grams;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationFoodsItemsInner &&
          other.foodId == foodId &&
          other.label == label &&
          other.category == category &&
          other.grams == grams;

  @override
  int get hashCode =>
      foodId.hashCode + label.hashCode + category.hashCode + grams.hashCode;

  factory AnnotationFoodsItemsInner.fromJson(Map<String, dynamic> json) =>
      _$AnnotationFoodsItemsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationFoodsItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

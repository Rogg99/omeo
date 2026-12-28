//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_ingredient.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationIngredient {
  /// Returns a new [AnnotationIngredient] instance.
  AnnotationIngredient({
    required this.foodId,

    required this.label,

    required this.grams,
  });

  @JsonKey(name: r'food_id', required: true, includeIfNull: false)
  final String foodId;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  // minimum: 0
  @JsonKey(name: r'grams', required: true, includeIfNull: false)
  final int grams;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationIngredient &&
          other.foodId == foodId &&
          other.label == label &&
          other.grams == grams;

  @override
  int get hashCode => foodId.hashCode + label.hashCode + grams.hashCode;

  factory AnnotationIngredient.fromJson(Map<String, dynamic> json) =>
      _$AnnotationIngredientFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationIngredientToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

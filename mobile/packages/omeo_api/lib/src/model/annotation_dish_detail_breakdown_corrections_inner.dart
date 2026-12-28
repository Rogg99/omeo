//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_dish_detail_breakdown_corrections_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationDishDetailBreakdownCorrectionsInner {
  /// Returns a new [AnnotationDishDetailBreakdownCorrectionsInner] instance.
  AnnotationDishDetailBreakdownCorrectionsInner({
    required this.key,

    required this.label,

    required this.count,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  // minimum: 1
  @JsonKey(name: r'count', required: true, includeIfNull: false)
  final int count;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationDishDetailBreakdownCorrectionsInner &&
          other.key == key &&
          other.label == label &&
          other.count == count;

  @override
  int get hashCode => key.hashCode + label.hashCode + count.hashCode;

  factory AnnotationDishDetailBreakdownCorrectionsInner.fromJson(
    Map<String, dynamic> json,
  ) => _$AnnotationDishDetailBreakdownCorrectionsInnerFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AnnotationDishDetailBreakdownCorrectionsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

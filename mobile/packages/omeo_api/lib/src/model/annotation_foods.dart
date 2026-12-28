//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_foods_items_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_foods.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationFoods {
  /// Returns a new [AnnotationFoods] instance.
  AnnotationFoods({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<AnnotationFoodsItemsInner> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationFoods && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory AnnotationFoods.fromJson(Map<String, dynamic> json) =>
      _$AnnotationFoodsFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationFoodsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

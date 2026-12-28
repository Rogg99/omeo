//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_dish_detail_breakdown_corrections_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_dish_detail_breakdown.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationDishDetailBreakdown {
  /// Returns a new [AnnotationDishDetailBreakdown] instance.
  AnnotationDishDetailBreakdown({
    required this.confirmed,

    required this.unusable,

    required this.skipped,

    required this.corrections,
  });

  // minimum: 0
  @JsonKey(name: r'confirmed', required: true, includeIfNull: false)
  final int confirmed;

  // minimum: 0
  @JsonKey(name: r'unusable', required: true, includeIfNull: false)
  final int unusable;

  // minimum: 0
  @JsonKey(name: r'skipped', required: true, includeIfNull: false)
  final int skipped;

  @JsonKey(name: r'corrections', required: true, includeIfNull: false)
  final List<AnnotationDishDetailBreakdownCorrectionsInner> corrections;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationDishDetailBreakdown &&
          other.confirmed == confirmed &&
          other.unusable == unusable &&
          other.skipped == skipped &&
          other.corrections == corrections;

  @override
  int get hashCode =>
      confirmed.hashCode +
      unusable.hashCode +
      skipped.hashCode +
      corrections.hashCode;

  factory AnnotationDishDetailBreakdown.fromJson(Map<String, dynamic> json) =>
      _$AnnotationDishDetailBreakdownFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationDishDetailBreakdownToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

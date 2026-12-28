//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_dish_family.dart';
import 'package:omeo_api/src/model/annotation_candidates_items_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_candidates.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationCandidates {
  /// Returns a new [AnnotationCandidates] instance.
  AnnotationCandidates({required this.items, required this.families});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<AnnotationCandidatesItemsInner> items;

  @JsonKey(name: r'families', required: true, includeIfNull: false)
  final List<AnnotationDishFamily> families;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationCandidates &&
          other.items == items &&
          other.families == families;

  @override
  int get hashCode => items.hashCode + families.hashCode;

  factory AnnotationCandidates.fromJson(Map<String, dynamic> json) =>
      _$AnnotationCandidatesFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationCandidatesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

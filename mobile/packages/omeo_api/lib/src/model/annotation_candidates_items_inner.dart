//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_dish_family.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_candidates_items_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationCandidatesItemsInner {
  /// Returns a new [AnnotationCandidatesItemsInner] instance.
  AnnotationCandidatesItemsInner({
    required this.key,

    required this.name,

    required this.family,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'family', required: true, includeIfNull: false)
  final AnnotationDishFamily family;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationCandidatesItemsInner &&
          other.key == key &&
          other.name == name &&
          other.family == family;

  @override
  int get hashCode => key.hashCode + name.hashCode + family.hashCode;

  factory AnnotationCandidatesItemsInner.fromJson(Map<String, dynamic> json) =>
      _$AnnotationCandidatesItemsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationCandidatesItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

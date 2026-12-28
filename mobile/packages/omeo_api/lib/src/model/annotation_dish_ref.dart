//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_dish_ref.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationDishRef {
  /// Returns a new [AnnotationDishRef] instance.
  AnnotationDishRef({
    required this.key,

    required this.label,

    required this.thumbUrl,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'thumb_url', required: true, includeIfNull: true)
  final String? thumbUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationDishRef &&
          other.key == key &&
          other.label == label &&
          other.thumbUrl == thumbUrl;

  @override
  int get hashCode =>
      key.hashCode +
      label.hashCode +
      (thumbUrl == null ? 0 : thumbUrl.hashCode);

  factory AnnotationDishRef.fromJson(Map<String, dynamic> json) =>
      _$AnnotationDishRefFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationDishRefToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

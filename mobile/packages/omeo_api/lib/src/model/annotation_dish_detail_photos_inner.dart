//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_dish_detail_photos_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationDishDetailPhotosInner {
  /// Returns a new [AnnotationDishDetailPhotosInner] instance.
  AnnotationDishDetailPhotosInner({
    required this.analysisId,

    required this.thumbUrl,

    required this.photoUrl,
  });

  @JsonKey(name: r'analysis_id', required: true, includeIfNull: false)
  final String analysisId;

  @JsonKey(name: r'thumb_url', required: true, includeIfNull: false)
  final String thumbUrl;

  @JsonKey(name: r'photo_url', required: true, includeIfNull: false)
  final String photoUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationDishDetailPhotosInner &&
          other.analysisId == analysisId &&
          other.thumbUrl == thumbUrl &&
          other.photoUrl == photoUrl;

  @override
  int get hashCode =>
      analysisId.hashCode + thumbUrl.hashCode + photoUrl.hashCode;

  factory AnnotationDishDetailPhotosInner.fromJson(Map<String, dynamic> json) =>
      _$AnnotationDishDetailPhotosInnerFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AnnotationDishDetailPhotosInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

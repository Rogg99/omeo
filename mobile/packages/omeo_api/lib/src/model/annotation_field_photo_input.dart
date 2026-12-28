//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_portion.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_field_photo_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationFieldPhotoInput {
  /// Returns a new [AnnotationFieldPhotoInput] instance.
  AnnotationFieldPhotoInput({
    required this.uploadId,

    required this.dishKey,

    this.portion,
  });

  @JsonKey(name: r'upload_id', required: true, includeIfNull: false)
  final String uploadId;

  @JsonKey(name: r'dish_key', required: true, includeIfNull: false)
  final String dishKey;

  @JsonKey(name: r'portion', required: false, includeIfNull: false)
  final AnnotationPortion? portion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationFieldPhotoInput &&
          other.uploadId == uploadId &&
          other.dishKey == dishKey &&
          other.portion == portion;

  @override
  int get hashCode =>
      uploadId.hashCode +
      dishKey.hashCode +
      (portion == null ? 0 : portion.hashCode);

  factory AnnotationFieldPhotoInput.fromJson(Map<String, dynamic> json) =>
      _$AnnotationFieldPhotoInputFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationFieldPhotoInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

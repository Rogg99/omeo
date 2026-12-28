//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_field_photo.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationFieldPhoto {
  /// Returns a new [AnnotationFieldPhoto] instance.
  AnnotationFieldPhoto({
    required this.analysisId,

    required this.dishKey,

    required this.dishLabel,
  });

  @JsonKey(name: r'analysis_id', required: true, includeIfNull: false)
  final String analysisId;

  @JsonKey(name: r'dish_key', required: true, includeIfNull: false)
  final String dishKey;

  @JsonKey(name: r'dish_label', required: true, includeIfNull: false)
  final String dishLabel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationFieldPhoto &&
          other.analysisId == analysisId &&
          other.dishKey == dishKey &&
          other.dishLabel == dishLabel;

  @override
  int get hashCode =>
      analysisId.hashCode + dishKey.hashCode + dishLabel.hashCode;

  factory AnnotationFieldPhoto.fromJson(Map<String, dynamic> json) =>
      _$AnnotationFieldPhotoFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationFieldPhotoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

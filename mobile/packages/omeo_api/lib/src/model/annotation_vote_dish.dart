//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_vote_dish.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationVoteDish {
  /// Returns a new [AnnotationVoteDish] instance.
  AnnotationVoteDish({required this.key, required this.label});

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationVoteDish && other.key == key && other.label == label;

  @override
  int get hashCode => key.hashCode + label.hashCode;

  factory AnnotationVoteDish.fromJson(Map<String, dynamic> json) =>
      _$AnnotationVoteDishFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationVoteDishToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

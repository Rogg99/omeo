//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_card_alternatives_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationCardAlternativesInner {
  /// Returns a new [AnnotationCardAlternativesInner] instance.
  AnnotationCardAlternativesInner({
    required this.key,

    required this.label,

    required this.probabilityPercent,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'probability_percent', required: true, includeIfNull: true)
  final int? probabilityPercent;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationCardAlternativesInner &&
          other.key == key &&
          other.label == label &&
          other.probabilityPercent == probabilityPercent;

  @override
  int get hashCode =>
      key.hashCode +
      label.hashCode +
      (probabilityPercent == null ? 0 : probabilityPercent.hashCode);

  factory AnnotationCardAlternativesInner.fromJson(Map<String, dynamic> json) =>
      _$AnnotationCardAlternativesInnerFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AnnotationCardAlternativesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

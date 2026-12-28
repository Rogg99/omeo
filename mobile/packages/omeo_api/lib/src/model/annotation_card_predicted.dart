//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_card_predicted.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationCardPredicted {
  /// Returns a new [AnnotationCardPredicted] instance.
  AnnotationCardPredicted({
    required this.key,

    required this.label,

    required this.confidencePercent,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  // minimum: 0
  // maximum: 100
  @JsonKey(name: r'confidence_percent', required: true, includeIfNull: false)
  final int confidencePercent;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationCardPredicted &&
          other.key == key &&
          other.label == label &&
          other.confidencePercent == confidencePercent;

  @override
  int get hashCode =>
      key.hashCode + label.hashCode + confidencePercent.hashCode;

  factory AnnotationCardPredicted.fromJson(Map<String, dynamic> json) =>
      _$AnnotationCardPredictedFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationCardPredictedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

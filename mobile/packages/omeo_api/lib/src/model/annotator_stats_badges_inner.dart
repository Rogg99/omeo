//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_stats_badges_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorStatsBadgesInner {
  /// Returns a new [AnnotatorStatsBadgesInner] instance.
  AnnotatorStatsBadgesInner({
    required this.key,

    required this.label,

    required this.reviews,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  // minimum: 1
  @JsonKey(name: r'reviews', required: true, includeIfNull: false)
  final int reviews;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorStatsBadgesInner &&
          other.key == key &&
          other.label == label &&
          other.reviews == reviews;

  @override
  int get hashCode => key.hashCode + label.hashCode + reviews.hashCode;

  factory AnnotatorStatsBadgesInner.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorStatsBadgesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorStatsBadgesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

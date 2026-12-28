//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_stats_weak_dishes_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorStatsWeakDishesInner {
  /// Returns a new [AnnotatorStatsWeakDishesInner] instance.
  AnnotatorStatsWeakDishesInner({
    required this.key,

    required this.label,

    required this.mistakes,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  // minimum: 1
  @JsonKey(name: r'mistakes', required: true, includeIfNull: false)
  final int mistakes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorStatsWeakDishesInner &&
          other.key == key &&
          other.label == label &&
          other.mistakes == mistakes;

  @override
  int get hashCode => key.hashCode + label.hashCode + mistakes.hashCode;

  factory AnnotatorStatsWeakDishesInner.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorStatsWeakDishesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorStatsWeakDishesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

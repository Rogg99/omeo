//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_dish_ref.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_dishes_confusions_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationDishesConfusionsInner {
  /// Returns a new [AnnotationDishesConfusionsInner] instance.
  AnnotationDishesConfusionsInner({
    required this.predicted,

    required this.correct,

    required this.count,
  });

  @JsonKey(name: r'predicted', required: true, includeIfNull: false)
  final AnnotationDishRef predicted;

  @JsonKey(name: r'correct', required: true, includeIfNull: false)
  final AnnotationDishRef correct;

  // minimum: 1
  @JsonKey(name: r'count', required: true, includeIfNull: false)
  final int count;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationDishesConfusionsInner &&
          other.predicted == predicted &&
          other.correct == correct &&
          other.count == count;

  @override
  int get hashCode => predicted.hashCode + correct.hashCode + count.hashCode;

  factory AnnotationDishesConfusionsInner.fromJson(Map<String, dynamic> json) =>
      _$AnnotationDishesConfusionsInnerFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AnnotationDishesConfusionsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

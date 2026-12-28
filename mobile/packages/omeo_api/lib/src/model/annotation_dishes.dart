//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_dishes_confusions_inner.dart';
import 'package:omeo_api/src/model/annotation_dish_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_dishes.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationDishes {
  /// Returns a new [AnnotationDishes] instance.
  AnnotationDishes({
    required this.period,

    required this.items,

    required this.aiAccuracyPercent,

    required this.aiAccuracyTrend,

    required this.confusions,
  });

  @JsonKey(name: r'period', required: true, includeIfNull: false)
  final AnnotationDishesPeriodEnum period;

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<AnnotationDishSummary> items;

  /// Part des avis qui confirment l'IA
  // minimum: 0
  // maximum: 100
  @JsonKey(name: r'ai_accuracy_percent', required: true, includeIfNull: true)
  final int? aiAccuracyPercent;

  /// Écart en points avec la période précédente (week seulement)
  @JsonKey(name: r'ai_accuracy_trend', required: true, includeIfNull: true)
  final int? aiAccuracyTrend;

  /// Paires les plus corrigées, au plus 5 (week seulement)
  @JsonKey(name: r'confusions', required: true, includeIfNull: false)
  final List<AnnotationDishesConfusionsInner> confusions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationDishes &&
          other.period == period &&
          other.items == items &&
          other.aiAccuracyPercent == aiAccuracyPercent &&
          other.aiAccuracyTrend == aiAccuracyTrend &&
          other.confusions == confusions;

  @override
  int get hashCode =>
      period.hashCode +
      items.hashCode +
      (aiAccuracyPercent == null ? 0 : aiAccuracyPercent.hashCode) +
      (aiAccuracyTrend == null ? 0 : aiAccuracyTrend.hashCode) +
      confusions.hashCode;

  factory AnnotationDishes.fromJson(Map<String, dynamic> json) =>
      _$AnnotationDishesFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationDishesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AnnotationDishesPeriodEnum {
  @JsonValue(r'day')
  day(r'day'),
  @JsonValue(r'week')
  week(r'week');

  const AnnotationDishesPeriodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

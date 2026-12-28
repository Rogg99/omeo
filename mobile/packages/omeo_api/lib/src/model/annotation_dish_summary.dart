//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_dish_state.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_dish_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationDishSummary {
  /// Returns a new [AnnotationDishSummary] instance.
  AnnotationDishSummary({
    required this.key,

    required this.label,

    required this.thumbUrl,

    required this.reviewsCount,

    required this.confirmedCount,

    required this.correctedCount,

    required this.agreementPercent,

    required this.state,

    required this.isNew,

    required this.daily,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'thumb_url', required: true, includeIfNull: true)
  final String? thumbUrl;

  // minimum: 0
  @JsonKey(name: r'reviews_count', required: true, includeIfNull: false)
  final int reviewsCount;

  // minimum: 0
  @JsonKey(name: r'confirmed_count', required: true, includeIfNull: false)
  final int confirmedCount;

  // minimum: 0
  @JsonKey(name: r'corrected_count', required: true, includeIfNull: false)
  final int correctedCount;

  /// Confirmations / (confirmations + corrections) ; null sans l'un ni l'autre
  // minimum: 0
  // maximum: 100
  @JsonKey(name: r'agreement_percent', required: true, includeIfNull: true)
  final int? agreementPercent;

  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final AnnotationDishState state;

  /// Premier avis sur ce plat dans la période
  @JsonKey(name: r'is_new', required: true, includeIfNull: false)
  final bool isNew;

  /// Avis par jour, du plus ancien à aujourd'hui (week) ; vide pour day
  @JsonKey(name: r'daily', required: true, includeIfNull: false)
  final List<int> daily;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationDishSummary &&
          other.key == key &&
          other.label == label &&
          other.thumbUrl == thumbUrl &&
          other.reviewsCount == reviewsCount &&
          other.confirmedCount == confirmedCount &&
          other.correctedCount == correctedCount &&
          other.agreementPercent == agreementPercent &&
          other.state == state &&
          other.isNew == isNew &&
          other.daily == daily;

  @override
  int get hashCode =>
      key.hashCode +
      label.hashCode +
      (thumbUrl == null ? 0 : thumbUrl.hashCode) +
      reviewsCount.hashCode +
      confirmedCount.hashCode +
      correctedCount.hashCode +
      (agreementPercent == null ? 0 : agreementPercent.hashCode) +
      state.hashCode +
      isNew.hashCode +
      daily.hashCode;

  factory AnnotationDishSummary.fromJson(Map<String, dynamic> json) =>
      _$AnnotationDishSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationDishSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

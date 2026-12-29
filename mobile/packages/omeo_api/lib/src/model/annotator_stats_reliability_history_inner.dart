//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_tier.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_stats_reliability_history_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorStatsReliabilityHistoryInner {
  /// Returns a new [AnnotatorStatsReliabilityHistoryInner] instance.
  AnnotatorStatsReliabilityHistoryInner({
    required this.day,

    required this.scorePercent,

    required this.tier,
  });

  @JsonKey(name: r'day', required: true, includeIfNull: false)
  final DateTime day;

  // minimum: 0
  // maximum: 100
  @JsonKey(name: r'score_percent', required: true, includeIfNull: true)
  final int? scorePercent;

  @JsonKey(name: r'tier', required: true, includeIfNull: false)
  final AnnotatorTier tier;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorStatsReliabilityHistoryInner &&
          other.day == day &&
          other.scorePercent == scorePercent &&
          other.tier == tier;

  @override
  int get hashCode =>
      day.hashCode +
      (scorePercent == null ? 0 : scorePercent.hashCode) +
      tier.hashCode;

  factory AnnotatorStatsReliabilityHistoryInner.fromJson(
    Map<String, dynamic> json,
  ) => _$AnnotatorStatsReliabilityHistoryInnerFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AnnotatorStatsReliabilityHistoryInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

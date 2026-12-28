//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_tier.dart';
import 'package:omeo_api/src/model/annotator_reliability_retrain.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_reliability.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorReliability {
  /// Returns a new [AnnotatorReliability] instance.
  AnnotatorReliability({
    required this.tier,

    required this.scorePercent,

    required this.judgedCount,

    required this.calibrationMin,

    required this.retrain,
  });

  @JsonKey(name: r'tier', required: true, includeIfNull: false)
  final AnnotatorTier tier;

  /// Avis corrects / avis jugés (contrôles comptés double)
  // minimum: 0
  // maximum: 100
  @JsonKey(name: r'score_percent', required: true, includeIfNull: true)
  final int? scorePercent;

  // minimum: 0
  @JsonKey(name: r'judged_count', required: true, includeIfNull: false)
  final int judgedCount;

  /// Avis jugés nécessaires pour sortir du calibrage
  // minimum: 0
  @JsonKey(name: r'calibration_min', required: true, includeIfNull: false)
  final int calibrationMin;

  @JsonKey(name: r'retrain', required: true, includeIfNull: true)
  final AnnotatorReliabilityRetrain? retrain;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorReliability &&
          other.tier == tier &&
          other.scorePercent == scorePercent &&
          other.judgedCount == judgedCount &&
          other.calibrationMin == calibrationMin &&
          other.retrain == retrain;

  @override
  int get hashCode =>
      tier.hashCode +
      (scorePercent == null ? 0 : scorePercent.hashCode) +
      judgedCount.hashCode +
      calibrationMin.hashCode +
      (retrain == null ? 0 : retrain.hashCode);

  factory AnnotatorReliability.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorReliabilityFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorReliabilityToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

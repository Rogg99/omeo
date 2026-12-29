//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_tier.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_annotator_detail_all_of_history.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnnotatorDetailAllOfHistory {
  /// Returns a new [AdminAnnotatorDetailAllOfHistory] instance.
  AdminAnnotatorDetailAllOfHistory({
    required this.day,

    required this.scorePercent,

    required this.tier,
  });

  @JsonKey(name: r'day', required: true, includeIfNull: false)
  final DateTime day;

  @JsonKey(name: r'score_percent', required: true, includeIfNull: true)
  final int? scorePercent;

  @JsonKey(name: r'tier', required: true, includeIfNull: false)
  final AnnotatorTier tier;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnnotatorDetailAllOfHistory &&
          other.day == day &&
          other.scorePercent == scorePercent &&
          other.tier == tier;

  @override
  int get hashCode =>
      day.hashCode +
      (scorePercent == null ? 0 : scorePercent.hashCode) +
      tier.hashCode;

  factory AdminAnnotatorDetailAllOfHistory.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminAnnotatorDetailAllOfHistoryFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminAnnotatorDetailAllOfHistoryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

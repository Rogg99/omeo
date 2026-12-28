//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_stats_leaderboard_top_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_stats_leaderboard.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorStatsLeaderboard {
  /// Returns a new [AnnotatorStatsLeaderboard] instance.
  AnnotatorStatsLeaderboard({
    required this.rank,

    required this.total,

    required this.points,

    required this.top,
  });

  // minimum: 1
  @JsonKey(name: r'rank', required: true, includeIfNull: true)
  final int? rank;

  // minimum: 0
  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  // minimum: 0
  @JsonKey(name: r'points', required: true, includeIfNull: false)
  final int points;

  @JsonKey(name: r'top', required: true, includeIfNull: false)
  final List<AnnotatorStatsLeaderboardTopInner> top;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorStatsLeaderboard &&
          other.rank == rank &&
          other.total == total &&
          other.points == points &&
          other.top == top;

  @override
  int get hashCode =>
      (rank == null ? 0 : rank.hashCode) +
      total.hashCode +
      points.hashCode +
      top.hashCode;

  factory AnnotatorStatsLeaderboard.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorStatsLeaderboardFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorStatsLeaderboardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

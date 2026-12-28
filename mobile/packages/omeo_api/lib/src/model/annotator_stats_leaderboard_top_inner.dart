//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_stats_leaderboard_top_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorStatsLeaderboardTopInner {
  /// Returns a new [AnnotatorStatsLeaderboardTopInner] instance.
  AnnotatorStatsLeaderboardTopInner({
    required this.rank,

    required this.name,

    required this.points,

    required this.me,
  });

  // minimum: 1
  @JsonKey(name: r'rank', required: true, includeIfNull: false)
  final int rank;

  /// Prénom et initiale du nom
  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  // minimum: 0
  @JsonKey(name: r'points', required: true, includeIfNull: false)
  final int points;

  @JsonKey(name: r'me', required: true, includeIfNull: false)
  final bool me;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorStatsLeaderboardTopInner &&
          other.rank == rank &&
          other.name == name &&
          other.points == points &&
          other.me == me;

  @override
  int get hashCode =>
      rank.hashCode + name.hashCode + points.hashCode + me.hashCode;

  factory AnnotatorStatsLeaderboardTopInner.fromJson(
    Map<String, dynamic> json,
  ) => _$AnnotatorStatsLeaderboardTopInnerFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AnnotatorStatsLeaderboardTopInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

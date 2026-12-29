//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_stats_badges_inner.dart';
import 'package:omeo_api/src/model/annotator_stats_reliability_history_inner.dart';
import 'package:omeo_api/src/model/annotator_stats_leaderboard.dart';
import 'package:omeo_api/src/model/annotator_stats_weak_dishes_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_stats.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorStats {
  /// Returns a new [AnnotatorStats] instance.
  AnnotatorStats({
    required this.todayCount,

    required this.dailyGoal,

    required this.streakDays,

    required this.weekCount,

    required this.weekCorrect,

    required this.rulesThisWeek,

    required this.badges,

    required this.weakDishes,

    required this.leaderboard,

    required this.reliabilityHistory,
  });

  // minimum: 0
  @JsonKey(name: r'today_count', required: true, includeIfNull: false)
  final int todayCount;

  // minimum: 1
  @JsonKey(name: r'daily_goal', required: true, includeIfNull: false)
  final int dailyGoal;

  /// Jours consécutifs avec au moins un avis
  // minimum: 0
  @JsonKey(name: r'streak_days', required: true, includeIfNull: false)
  final int streakDays;

  // minimum: 0
  @JsonKey(name: r'week_count', required: true, includeIfNull: false)
  final int weekCount;

  /// Avis jugés corrects cette semaine
  // minimum: 0
  @JsonKey(name: r'week_correct', required: true, includeIfNull: false)
  final int weekCorrect;

  /// Corrections de l'annotateur devenues règles cette semaine
  // minimum: 0
  @JsonKey(name: r'rules_this_week', required: true, includeIfNull: false)
  final int rulesThisWeek;

  /// Plats maîtrisés
  @JsonKey(name: r'badges', required: true, includeIfNull: false)
  final List<AnnotatorStatsBadgesInner> badges;

  /// Plats où l'annotateur se trompe le plus (3 au plus)
  @JsonKey(name: r'weak_dishes', required: true, includeIfNull: false)
  final List<AnnotatorStatsWeakDishesInner> weakDishes;

  @JsonKey(name: r'leaderboard', required: true, includeIfNull: false)
  final AnnotatorStatsLeaderboard leaderboard;

  /// Score et palier figés chaque nuit, sur 28 jours au plus, du plus ancien au plus récent (F14)
  @JsonKey(name: r'reliability_history', required: true, includeIfNull: false)
  final List<AnnotatorStatsReliabilityHistoryInner> reliabilityHistory;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorStats &&
          other.todayCount == todayCount &&
          other.dailyGoal == dailyGoal &&
          other.streakDays == streakDays &&
          other.weekCount == weekCount &&
          other.weekCorrect == weekCorrect &&
          other.rulesThisWeek == rulesThisWeek &&
          other.badges == badges &&
          other.weakDishes == weakDishes &&
          other.leaderboard == leaderboard &&
          other.reliabilityHistory == reliabilityHistory;

  @override
  int get hashCode =>
      todayCount.hashCode +
      dailyGoal.hashCode +
      streakDays.hashCode +
      weekCount.hashCode +
      weekCorrect.hashCode +
      rulesThisWeek.hashCode +
      badges.hashCode +
      weakDishes.hashCode +
      leaderboard.hashCode +
      reliabilityHistory.hashCode;

  factory AnnotatorStats.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorStatsFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorStatsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'day_activity.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DayActivity {
  /// Returns a new [DayActivity] instance.
  DayActivity({
    required this.steps,

    required this.stepsGoal,

    required this.stepsPercent,

    required this.source_,

    required this.syncedAt,
  });

  // minimum: 0
  @JsonKey(name: r'steps', required: true, includeIfNull: false)
  final int steps;

  // minimum: 0
  @JsonKey(name: r'steps_goal', required: true, includeIfNull: false)
  final int stepsGoal;

  /// 0-100+ (arrondi API)
  // minimum: 0
  @JsonKey(name: r'steps_percent', required: true, includeIfNull: false)
  final int stepsPercent;

  @JsonKey(name: r'source', required: true, includeIfNull: true)
  final DayActivitySource_Enum? source_;

  @JsonKey(name: r'synced_at', required: true, includeIfNull: true)
  final DateTime? syncedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DayActivity &&
          other.steps == steps &&
          other.stepsGoal == stepsGoal &&
          other.stepsPercent == stepsPercent &&
          other.source_ == source_ &&
          other.syncedAt == syncedAt;

  @override
  int get hashCode =>
      steps.hashCode +
      stepsGoal.hashCode +
      stepsPercent.hashCode +
      (source_ == null ? 0 : source_.hashCode) +
      (syncedAt == null ? 0 : syncedAt.hashCode);

  factory DayActivity.fromJson(Map<String, dynamic> json) =>
      _$DayActivityFromJson(json);

  Map<String, dynamic> toJson() => _$DayActivityToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DayActivitySource_Enum {
  @JsonValue(r'health_connect')
  healthConnect(r'health_connect'),
  @JsonValue(r'apple_health')
  appleHealth(r'apple_health'),
  @JsonValue(r'manual')
  manual(r'manual');

  const DayActivitySource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}

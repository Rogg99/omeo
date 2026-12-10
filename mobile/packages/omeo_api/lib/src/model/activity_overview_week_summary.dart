//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'activity_overview_week_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActivityOverviewWeekSummary {
  /// Returns a new [ActivityOverviewWeekSummary] instance.
  ActivityOverviewWeekSummary({
    required this.averageDifferenceKcal,

    required this.status,

    required this.label,

    required this.averageSteps,

    required this.averageBurnedKcal,

    required this.workoutsCount,
  });

  @JsonKey(
    name: r'average_difference_kcal',
    required: true,
    includeIfNull: false,
  )
  final int averageDifferenceKcal;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final ActivityOverviewWeekSummaryStatusEnum status;

  /// Texte traduit
  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  // minimum: 0
  @JsonKey(name: r'average_steps', required: true, includeIfNull: false)
  final int averageSteps;

  // minimum: 0
  @JsonKey(name: r'average_burned_kcal', required: true, includeIfNull: false)
  final int averageBurnedKcal;

  // minimum: 0
  @JsonKey(name: r'workouts_count', required: true, includeIfNull: false)
  final int workoutsCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActivityOverviewWeekSummary &&
          other.averageDifferenceKcal == averageDifferenceKcal &&
          other.status == status &&
          other.label == label &&
          other.averageSteps == averageSteps &&
          other.averageBurnedKcal == averageBurnedKcal &&
          other.workoutsCount == workoutsCount;

  @override
  int get hashCode =>
      averageDifferenceKcal.hashCode +
      status.hashCode +
      label.hashCode +
      averageSteps.hashCode +
      averageBurnedKcal.hashCode +
      workoutsCount.hashCode;

  factory ActivityOverviewWeekSummary.fromJson(Map<String, dynamic> json) =>
      _$ActivityOverviewWeekSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$ActivityOverviewWeekSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ActivityOverviewWeekSummaryStatusEnum {
  @JsonValue(r'deficit')
  deficit(r'deficit'),
  @JsonValue(r'balanced')
  balanced(r'balanced'),
  @JsonValue(r'surplus')
  surplus(r'surplus');

  const ActivityOverviewWeekSummaryStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

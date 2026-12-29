//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'weekly_card.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WeeklyCard {
  /// Returns a new [WeeklyCard] instance.
  WeeklyCard({
    required this.weekStart,

    required this.daysTracked,

    required this.meals,

    required this.bestDay,

    required this.topDish,

    required this.streak,

    required this.firstName,
  });

  @JsonKey(name: r'week_start', required: true, includeIfNull: false)
  final DateTime weekStart;

  @JsonKey(name: r'days_tracked', required: true, includeIfNull: false)
  final int daysTracked;

  @JsonKey(name: r'meals', required: true, includeIfNull: false)
  final int meals;

  @JsonKey(name: r'best_day', required: true, includeIfNull: true)
  final DateTime? bestDay;

  @JsonKey(name: r'top_dish', required: true, includeIfNull: true)
  final String? topDish;

  @JsonKey(name: r'streak', required: true, includeIfNull: false)
  final int streak;

  @JsonKey(name: r'first_name', required: true, includeIfNull: false)
  final String firstName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyCard &&
          other.weekStart == weekStart &&
          other.daysTracked == daysTracked &&
          other.meals == meals &&
          other.bestDay == bestDay &&
          other.topDish == topDish &&
          other.streak == streak &&
          other.firstName == firstName;

  @override
  int get hashCode =>
      weekStart.hashCode +
      daysTracked.hashCode +
      meals.hashCode +
      (bestDay == null ? 0 : bestDay.hashCode) +
      (topDish == null ? 0 : topDish.hashCode) +
      streak.hashCode +
      firstName.hashCode;

  factory WeeklyCard.fromJson(Map<String, dynamic> json) =>
      _$WeeklyCardFromJson(json);

  Map<String, dynamic> toJson() => _$WeeklyCardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

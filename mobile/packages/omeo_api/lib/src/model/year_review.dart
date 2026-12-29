//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'year_review.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class YearReview {
  /// Returns a new [YearReview] instance.
  YearReview({
    required this.year,

    required this.meals,

    required this.daysTracked,

    required this.bestStreak,

    required this.badges,

    required this.topDishes,

    required this.firstName,
  });

  @JsonKey(name: r'year', required: true, includeIfNull: false)
  final int year;

  @JsonKey(name: r'meals', required: true, includeIfNull: false)
  final int meals;

  @JsonKey(name: r'days_tracked', required: true, includeIfNull: false)
  final int daysTracked;

  @JsonKey(name: r'best_streak', required: true, includeIfNull: false)
  final int bestStreak;

  @JsonKey(name: r'badges', required: true, includeIfNull: false)
  final int badges;

  @JsonKey(name: r'top_dishes', required: true, includeIfNull: false)
  final List<String> topDishes;

  @JsonKey(name: r'first_name', required: true, includeIfNull: false)
  final String firstName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is YearReview &&
          other.year == year &&
          other.meals == meals &&
          other.daysTracked == daysTracked &&
          other.bestStreak == bestStreak &&
          other.badges == badges &&
          other.topDishes == topDishes &&
          other.firstName == firstName;

  @override
  int get hashCode =>
      year.hashCode +
      meals.hashCode +
      daysTracked.hashCode +
      bestStreak.hashCode +
      badges.hashCode +
      topDishes.hashCode +
      firstName.hashCode;

  factory YearReview.fromJson(Map<String, dynamic> json) =>
      _$YearReviewFromJson(json);

  Map<String, dynamic> toJson() => _$YearReviewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_tier.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_annotator_row.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnnotatorRow {
  /// Returns a new [AdminAnnotatorRow] instance.
  AdminAnnotatorRow({
    required this.id,

    required this.name,

    required this.email,

    required this.country,

    required this.status,

    required this.tier,

    required this.scorePercent,

    required this.trendPoints,

    required this.judgedCount,

    required this.weekReviews,

    required this.weekCorrect,

    required this.weekEarnedCents,

    required this.isValidator,

    required this.suspendedReason,

    required this.since,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// Prénom et initiale
  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'email', required: true, includeIfNull: false)
  final String email;

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AdminAnnotatorRowStatusEnum status;

  @JsonKey(name: r'tier', required: true, includeIfNull: false)
  final AnnotatorTier tier;

  @JsonKey(name: r'score_percent', required: true, includeIfNull: true)
  final int? scorePercent;

  /// Écart de score avec il y a 7 jours, en points
  @JsonKey(name: r'trend_points', required: true, includeIfNull: true)
  final int? trendPoints;

  @JsonKey(name: r'judged_count', required: true, includeIfNull: false)
  final int judgedCount;

  @JsonKey(name: r'week_reviews', required: true, includeIfNull: false)
  final int weekReviews;

  /// Retours corrects payables de la semaine en cours
  @JsonKey(name: r'week_correct', required: true, includeIfNull: false)
  final int weekCorrect;

  @JsonKey(name: r'week_earned_cents', required: true, includeIfNull: false)
  final int weekEarnedCents;

  @JsonKey(name: r'is_validator', required: true, includeIfNull: false)
  final bool isValidator;

  @JsonKey(name: r'suspended_reason', required: true, includeIfNull: true)
  final String? suspendedReason;

  @JsonKey(name: r'since', required: true, includeIfNull: false)
  final DateTime since;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnnotatorRow &&
          other.id == id &&
          other.name == name &&
          other.email == email &&
          other.country == country &&
          other.status == status &&
          other.tier == tier &&
          other.scorePercent == scorePercent &&
          other.trendPoints == trendPoints &&
          other.judgedCount == judgedCount &&
          other.weekReviews == weekReviews &&
          other.weekCorrect == weekCorrect &&
          other.weekEarnedCents == weekEarnedCents &&
          other.isValidator == isValidator &&
          other.suspendedReason == suspendedReason &&
          other.since == since;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      email.hashCode +
      country.hashCode +
      status.hashCode +
      tier.hashCode +
      (scorePercent == null ? 0 : scorePercent.hashCode) +
      (trendPoints == null ? 0 : trendPoints.hashCode) +
      judgedCount.hashCode +
      weekReviews.hashCode +
      weekCorrect.hashCode +
      weekEarnedCents.hashCode +
      isValidator.hashCode +
      (suspendedReason == null ? 0 : suspendedReason.hashCode) +
      since.hashCode;

  factory AdminAnnotatorRow.fromJson(Map<String, dynamic> json) =>
      _$AdminAnnotatorRowFromJson(json);

  Map<String, dynamic> toJson() => _$AdminAnnotatorRowToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminAnnotatorRowStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'suspended')
  suspended(r'suspended');

  const AdminAnnotatorRowStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

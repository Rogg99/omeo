//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/admin_payroll_statement.dart';
import 'package:omeo_api/src/model/annotator_tier.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_history.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_adjustments.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_breakdown.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_warnings.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_events.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_weak_dishes.dart';
import 'package:omeo_api/src/model/admin_payout_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_annotator_detail.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnnotatorDetail {
  /// Returns a new [AdminAnnotatorDetail] instance.
  AdminAnnotatorDetail({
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

    required this.history,

    required this.breakdown,

    required this.controlRatePercent,

    required this.weakDishes,

    required this.medianReviewMs,

    required this.warnings,

    required this.events,

    required this.statements,

    required this.adjustments,

    required this.payout,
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
  final AdminAnnotatorDetailStatusEnum status;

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

  @JsonKey(name: r'history', required: true, includeIfNull: false)
  final List<AdminAnnotatorDetailAllOfHistory> history;

  @JsonKey(name: r'breakdown', required: true, includeIfNull: false)
  final AdminAnnotatorDetailAllOfBreakdown breakdown;

  @JsonKey(name: r'control_rate_percent', required: true, includeIfNull: true)
  final int? controlRatePercent;

  @JsonKey(name: r'weak_dishes', required: true, includeIfNull: false)
  final List<AdminAnnotatorDetailAllOfWeakDishes> weakDishes;

  @JsonKey(name: r'median_review_ms', required: true, includeIfNull: true)
  final int? medianReviewMs;

  @JsonKey(name: r'warnings', required: true, includeIfNull: false)
  final List<AdminAnnotatorDetailAllOfWarnings> warnings;

  /// Changements de palier et actions de l'équipe (journal d'audit)
  @JsonKey(name: r'events', required: true, includeIfNull: false)
  final List<AdminAnnotatorDetailAllOfEvents> events;

  @JsonKey(name: r'statements', required: true, includeIfNull: false)
  final List<AdminPayrollStatement> statements;

  @JsonKey(name: r'adjustments', required: true, includeIfNull: false)
  final List<AdminAnnotatorDetailAllOfAdjustments> adjustments;

  @JsonKey(name: r'payout', required: true, includeIfNull: true)
  final AdminPayoutSummary? payout;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnnotatorDetail &&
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
          other.since == since &&
          other.history == history &&
          other.breakdown == breakdown &&
          other.controlRatePercent == controlRatePercent &&
          other.weakDishes == weakDishes &&
          other.medianReviewMs == medianReviewMs &&
          other.warnings == warnings &&
          other.events == events &&
          other.statements == statements &&
          other.adjustments == adjustments &&
          other.payout == payout;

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
      since.hashCode +
      history.hashCode +
      breakdown.hashCode +
      (controlRatePercent == null ? 0 : controlRatePercent.hashCode) +
      weakDishes.hashCode +
      (medianReviewMs == null ? 0 : medianReviewMs.hashCode) +
      warnings.hashCode +
      events.hashCode +
      statements.hashCode +
      adjustments.hashCode +
      (payout == null ? 0 : payout.hashCode);

  factory AdminAnnotatorDetail.fromJson(Map<String, dynamic> json) =>
      _$AdminAnnotatorDetailFromJson(json);

  Map<String, dynamic> toJson() => _$AdminAnnotatorDetailToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminAnnotatorDetailStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'suspended')
  suspended(r'suspended');

  const AdminAnnotatorDetailStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

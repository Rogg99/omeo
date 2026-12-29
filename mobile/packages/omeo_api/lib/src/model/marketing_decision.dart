//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/marketing_level.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_decision.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingDecision {
  /// Returns a new [MarketingDecision] instance.
  MarketingDecision({
    required this.id,

    required this.level,

    required this.decider,

    required this.action,

    required this.targetType,

    required this.targetId,

    required this.detail,

    required this.outcome,

    required this.createdAt,

    required this.resolvedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'level', required: true, includeIfNull: false)
  final MarketingLevel level;

  @JsonKey(name: r'decider', required: true, includeIfNull: false)
  final MarketingDecisionDeciderEnum decider;

  @JsonKey(name: r'action', required: true, includeIfNull: false)
  final String action;

  @JsonKey(name: r'target_type', required: true, includeIfNull: false)
  final String targetType;

  @JsonKey(name: r'target_id', required: true, includeIfNull: false)
  final String targetId;

  @JsonKey(name: r'detail', required: true, includeIfNull: false)
  final Map<String, Object> detail;

  @JsonKey(name: r'outcome', required: true, includeIfNull: false)
  final MarketingDecisionOutcomeEnum outcome;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'resolved_at', required: true, includeIfNull: true)
  final DateTime? resolvedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingDecision &&
          other.id == id &&
          other.level == level &&
          other.decider == decider &&
          other.action == action &&
          other.targetType == targetType &&
          other.targetId == targetId &&
          other.detail == detail &&
          other.outcome == outcome &&
          other.createdAt == createdAt &&
          other.resolvedAt == resolvedAt;

  @override
  int get hashCode =>
      id.hashCode +
      level.hashCode +
      decider.hashCode +
      action.hashCode +
      targetType.hashCode +
      targetId.hashCode +
      detail.hashCode +
      outcome.hashCode +
      createdAt.hashCode +
      (resolvedAt == null ? 0 : resolvedAt.hashCode);

  factory MarketingDecision.fromJson(Map<String, dynamic> json) =>
      _$MarketingDecisionFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingDecisionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MarketingDecisionDeciderEnum {
  @JsonValue(r'rule')
  rule(r'rule'),
  @JsonValue(r'gestionnaire')
  gestionnaire(r'gestionnaire'),
  @JsonValue(r'operator')
  operator_(r'operator');

  const MarketingDecisionDeciderEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MarketingDecisionOutcomeEnum {
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'done')
  done(r'done'),
  @JsonValue(r'approved')
  approved(r'approved'),
  @JsonValue(r'refused')
  refused(r'refused');

  const MarketingDecisionOutcomeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_reliability.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Annotator {
  /// Returns a new [Annotator] instance.
  Annotator({
    required this.country,

    required this.status,

    required this.since,

    required this.isValidator,

    required this.payoutReady,

    required this.reliability,

    this.suspendedReason,
  });

  /// ISO 3166-1 alpha-2
  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AnnotatorStatusEnum status;

  @JsonKey(name: r'since', required: true, includeIfNull: false)
  final DateTime since;

  /// Peut trancher les analyses en désaccord (F8)
  @JsonKey(name: r'is_validator', required: true, includeIfNull: false)
  final bool isValidator;

  /// Profil de paiement vérifié ; sans lui, la file répond 403 payout_method_required (F15)
  @JsonKey(name: r'payout_ready', required: true, includeIfNull: false)
  final bool payoutReady;

  @JsonKey(name: r'reliability', required: true, includeIfNull: false)
  final AnnotatorReliability reliability;

  /// Motif montré sur l écran de suspension (F14) ; null pour un compte actif
  @JsonKey(name: r'suspended_reason', required: false, includeIfNull: false)
  final AnnotatorSuspendedReasonEnum? suspendedReason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Annotator &&
          other.country == country &&
          other.status == status &&
          other.since == since &&
          other.isValidator == isValidator &&
          other.payoutReady == payoutReady &&
          other.reliability == reliability &&
          other.suspendedReason == suspendedReason;

  @override
  int get hashCode =>
      country.hashCode +
      status.hashCode +
      since.hashCode +
      isValidator.hashCode +
      payoutReady.hashCode +
      reliability.hashCode +
      (suspendedReason == null ? 0 : suspendedReason.hashCode);

  factory Annotator.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AnnotatorStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'suspended')
  suspended(r'suspended');

  const AnnotatorStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// Motif montré sur l écran de suspension (F14) ; null pour un compte actif
enum AnnotatorSuspendedReasonEnum {
  @JsonValue(r'anomaly')
  anomaly(r'anomaly'),
  @JsonValue(r'reliability')
  reliability(r'reliability'),
  @JsonValue(r'team')
  team(r'team');

  const AnnotatorSuspendedReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

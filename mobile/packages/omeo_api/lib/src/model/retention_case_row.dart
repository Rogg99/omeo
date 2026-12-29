//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/retention_offer_offer.dart';
import 'package:omeo_api/src/model/retention_offer_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'retention_case_row.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RetentionCaseRow {
  /// Returns a new [RetentionCaseRow] instance.
  RetentionCaseRow({
    required this.id,

    required this.reason,

    required this.offerKind,

    required this.offer,

    required this.status,

    required this.expiresAt,

    required this.trigger,

    required this.userId,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// Motif donné
  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @JsonKey(name: r'offer_kind', required: true, includeIfNull: false)
  final RetentionOfferKind offerKind;

  @JsonKey(name: r'offer', required: true, includeIfNull: false)
  final RetentionOfferOffer offer;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final RetentionCaseRowStatusEnum status;

  @JsonKey(name: r'expires_at', required: true, includeIfNull: true)
  final DateTime? expiresAt;

  @JsonKey(name: r'trigger', required: true, includeIfNull: false)
  final RetentionCaseRowTriggerEnum trigger;

  @JsonKey(name: r'user_id', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetentionCaseRow &&
          other.id == id &&
          other.reason == reason &&
          other.offerKind == offerKind &&
          other.offer == offer &&
          other.status == status &&
          other.expiresAt == expiresAt &&
          other.trigger == trigger &&
          other.userId == userId &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      reason.hashCode +
      offerKind.hashCode +
      offer.hashCode +
      status.hashCode +
      (expiresAt == null ? 0 : expiresAt.hashCode) +
      trigger.hashCode +
      userId.hashCode +
      createdAt.hashCode;

  factory RetentionCaseRow.fromJson(Map<String, dynamic> json) =>
      _$RetentionCaseRowFromJson(json);

  Map<String, dynamic> toJson() => _$RetentionCaseRowToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum RetentionCaseRowStatusEnum {
  @JsonValue(r'offered')
  offered(r'offered'),
  @JsonValue(r'accepted')
  accepted(r'accepted'),
  @JsonValue(r'declined')
  declined(r'declined'),
  @JsonValue(r'expired')
  expired(r'expired');

  const RetentionCaseRowStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum RetentionCaseRowTriggerEnum {
  @JsonValue(r'cancel_flow')
  cancelFlow(r'cancel_flow'),
  @JsonValue(r'store_cancel')
  storeCancel(r'store_cancel'),
  @JsonValue(r'refund_request')
  refundRequest(r'refund_request');

  const RetentionCaseRowTriggerEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

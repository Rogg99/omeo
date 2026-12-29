//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/retention_offer_offer.dart';
import 'package:omeo_api/src/model/retention_offer_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'retention_offer.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RetentionOffer {
  /// Returns a new [RetentionOffer] instance.
  RetentionOffer({
    required this.id,

    required this.reason,

    required this.offerKind,

    required this.offer,

    required this.status,

    required this.expiresAt,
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
  final RetentionOfferStatusEnum status;

  @JsonKey(name: r'expires_at', required: true, includeIfNull: true)
  final DateTime? expiresAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetentionOffer &&
          other.id == id &&
          other.reason == reason &&
          other.offerKind == offerKind &&
          other.offer == offer &&
          other.status == status &&
          other.expiresAt == expiresAt;

  @override
  int get hashCode =>
      id.hashCode +
      reason.hashCode +
      offerKind.hashCode +
      offer.hashCode +
      status.hashCode +
      (expiresAt == null ? 0 : expiresAt.hashCode);

  factory RetentionOffer.fromJson(Map<String, dynamic> json) =>
      _$RetentionOfferFromJson(json);

  Map<String, dynamic> toJson() => _$RetentionOfferToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum RetentionOfferStatusEnum {
  @JsonValue(r'offered')
  offered(r'offered'),
  @JsonValue(r'accepted')
  accepted(r'accepted'),
  @JsonValue(r'declined')
  declined(r'declined'),
  @JsonValue(r'expired')
  expired(r'expired');

  const RetentionOfferStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

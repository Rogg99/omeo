//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_freeze.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingFreeze {
  /// Returns a new [MarketingFreeze] instance.
  MarketingFreeze({
    required this.country,

    required this.reason,

    required this.createdAt,

    required this.liftedAt,
  });

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'lifted_at', required: true, includeIfNull: true)
  final DateTime? liftedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingFreeze &&
          other.country == country &&
          other.reason == reason &&
          other.createdAt == createdAt &&
          other.liftedAt == liftedAt;

  @override
  int get hashCode =>
      country.hashCode +
      reason.hashCode +
      createdAt.hashCode +
      (liftedAt == null ? 0 : liftedAt.hashCode);

  factory MarketingFreeze.fromJson(Map<String, dynamic> json) =>
      _$MarketingFreezeFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingFreezeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

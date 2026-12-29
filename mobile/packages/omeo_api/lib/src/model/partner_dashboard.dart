//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'partner_dashboard.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PartnerDashboard {
  /// Returns a new [PartnerDashboard] instance.
  PartnerDashboard({
    required this.clicks,

    required this.signups,

    required this.promoCode,

    required this.promoRedemptions,

    required this.byMonth,
  });

  @JsonKey(name: r'clicks', required: true, includeIfNull: false)
  final int clicks;

  @JsonKey(name: r'signups', required: true, includeIfNull: false)
  final int signups;

  @JsonKey(name: r'promo_code', required: true, includeIfNull: true)
  final String? promoCode;

  @JsonKey(name: r'promo_redemptions', required: true, includeIfNull: false)
  final int promoRedemptions;

  @JsonKey(name: r'by_month', required: true, includeIfNull: false)
  final List<int> byMonth;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PartnerDashboard &&
          other.clicks == clicks &&
          other.signups == signups &&
          other.promoCode == promoCode &&
          other.promoRedemptions == promoRedemptions &&
          other.byMonth == byMonth;

  @override
  int get hashCode =>
      clicks.hashCode +
      signups.hashCode +
      (promoCode == null ? 0 : promoCode.hashCode) +
      promoRedemptions.hashCode +
      byMonth.hashCode;

  factory PartnerDashboard.fromJson(Map<String, dynamic> json) =>
      _$PartnerDashboardFromJson(json);

  Map<String, dynamic> toJson() => _$PartnerDashboardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

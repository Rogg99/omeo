//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/partner_dashboard.dart';
import 'package:omeo_api/src/model/partner_stage.dart';
import 'package:omeo_api/src/model/partner_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_get_partner_dashboard200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminGetPartnerDashboard200Response {
  /// Returns a new [AdminGetPartnerDashboard200Response] instance.
  AdminGetPartnerDashboard200Response({
    required this.id,

    required this.name,

    required this.kind,

    required this.country,

    required this.city,

    required this.website,

    required this.contactEmail,

    required this.audienceSize,

    required this.notes,

    required this.score,

    required this.stage,

    required this.reward,

    required this.promoCode,

    required this.lastContactAt,

    required this.nextFollowupAt,

    required this.followups,

    required this.dashboard,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final PartnerKind kind;

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'city', required: true, includeIfNull: false)
  final String city;

  @JsonKey(name: r'website', required: true, includeIfNull: false)
  final String website;

  @JsonKey(name: r'contact_email', required: true, includeIfNull: false)
  final String contactEmail;

  @JsonKey(name: r'audience_size', required: true, includeIfNull: false)
  final int audienceSize;

  @JsonKey(name: r'notes', required: true, includeIfNull: false)
  final String notes;

  // minimum: 0
  // maximum: 100
  @JsonKey(name: r'score', required: true, includeIfNull: false)
  final int score;

  @JsonKey(name: r'stage', required: true, includeIfNull: false)
  final PartnerStage stage;

  @JsonKey(name: r'reward', required: true, includeIfNull: false)
  final String reward;

  @JsonKey(name: r'promo_code', required: true, includeIfNull: true)
  final String? promoCode;

  @JsonKey(name: r'last_contact_at', required: true, includeIfNull: true)
  final DateTime? lastContactAt;

  @JsonKey(name: r'next_followup_at', required: true, includeIfNull: true)
  final DateTime? nextFollowupAt;

  @JsonKey(name: r'followups', required: true, includeIfNull: false)
  final int followups;

  @JsonKey(name: r'dashboard', required: true, includeIfNull: false)
  final PartnerDashboard dashboard;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminGetPartnerDashboard200Response &&
          other.id == id &&
          other.name == name &&
          other.kind == kind &&
          other.country == country &&
          other.city == city &&
          other.website == website &&
          other.contactEmail == contactEmail &&
          other.audienceSize == audienceSize &&
          other.notes == notes &&
          other.score == score &&
          other.stage == stage &&
          other.reward == reward &&
          other.promoCode == promoCode &&
          other.lastContactAt == lastContactAt &&
          other.nextFollowupAt == nextFollowupAt &&
          other.followups == followups &&
          other.dashboard == dashboard;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      kind.hashCode +
      country.hashCode +
      city.hashCode +
      website.hashCode +
      contactEmail.hashCode +
      audienceSize.hashCode +
      notes.hashCode +
      score.hashCode +
      stage.hashCode +
      reward.hashCode +
      (promoCode == null ? 0 : promoCode.hashCode) +
      (lastContactAt == null ? 0 : lastContactAt.hashCode) +
      (nextFollowupAt == null ? 0 : nextFollowupAt.hashCode) +
      followups.hashCode +
      dashboard.hashCode;

  factory AdminGetPartnerDashboard200Response.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminGetPartnerDashboard200ResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminGetPartnerDashboard200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

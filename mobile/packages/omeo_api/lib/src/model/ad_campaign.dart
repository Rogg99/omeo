//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ad_campaign.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdCampaign {
  /// Returns a new [AdCampaign] instance.
  AdCampaign({
    required this.id,

    required this.name,

    required this.platform,

    required this.country,

    required this.segment,

    required this.dailyBudgetCents,

    required this.totalBudgetCents,

    required this.spentCents,

    required this.installs,

    required this.subscribers,

    required this.costPerSubscriberCents,

    required this.status,

    required this.pausedReason,

    required this.link,

    required this.startsOn,

    required this.endsOn,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'platform', required: true, includeIfNull: false)
  final AdCampaignPlatformEnum platform;

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'segment', required: true, includeIfNull: false)
  final Map<String, Object> segment;

  @JsonKey(name: r'daily_budget_cents', required: true, includeIfNull: false)
  final int dailyBudgetCents;

  @JsonKey(name: r'total_budget_cents', required: true, includeIfNull: false)
  final int totalBudgetCents;

  @JsonKey(name: r'spent_cents', required: true, includeIfNull: false)
  final int spentCents;

  @JsonKey(name: r'installs', required: true, includeIfNull: false)
  final int installs;

  @JsonKey(name: r'subscribers', required: true, includeIfNull: false)
  final int subscribers;

  @JsonKey(
    name: r'cost_per_subscriber_cents',
    required: true,
    includeIfNull: true,
  )
  final int? costPerSubscriberCents;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AdCampaignStatusEnum status;

  @JsonKey(name: r'paused_reason', required: true, includeIfNull: false)
  final String pausedReason;

  @JsonKey(name: r'link', required: true, includeIfNull: true)
  final String? link;

  @JsonKey(name: r'starts_on', required: true, includeIfNull: false)
  final DateTime startsOn;

  @JsonKey(name: r'ends_on', required: true, includeIfNull: false)
  final DateTime endsOn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdCampaign &&
          other.id == id &&
          other.name == name &&
          other.platform == platform &&
          other.country == country &&
          other.segment == segment &&
          other.dailyBudgetCents == dailyBudgetCents &&
          other.totalBudgetCents == totalBudgetCents &&
          other.spentCents == spentCents &&
          other.installs == installs &&
          other.subscribers == subscribers &&
          other.costPerSubscriberCents == costPerSubscriberCents &&
          other.status == status &&
          other.pausedReason == pausedReason &&
          other.link == link &&
          other.startsOn == startsOn &&
          other.endsOn == endsOn;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      platform.hashCode +
      country.hashCode +
      segment.hashCode +
      dailyBudgetCents.hashCode +
      totalBudgetCents.hashCode +
      spentCents.hashCode +
      installs.hashCode +
      subscribers.hashCode +
      (costPerSubscriberCents == null ? 0 : costPerSubscriberCents.hashCode) +
      status.hashCode +
      pausedReason.hashCode +
      (link == null ? 0 : link.hashCode) +
      startsOn.hashCode +
      endsOn.hashCode;

  factory AdCampaign.fromJson(Map<String, dynamic> json) =>
      _$AdCampaignFromJson(json);

  Map<String, dynamic> toJson() => _$AdCampaignToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdCampaignPlatformEnum {
  @JsonValue(r'meta')
  meta(r'meta'),
  @JsonValue(r'tiktok')
  tiktok(r'tiktok'),
  @JsonValue(r'google')
  google(r'google');

  const AdCampaignPlatformEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum AdCampaignStatusEnum {
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'paused')
  paused(r'paused'),
  @JsonValue(r'ended')
  ended(r'ended');

  const AdCampaignStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

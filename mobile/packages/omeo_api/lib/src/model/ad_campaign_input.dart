//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/ad_campaign_input_segment.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ad_campaign_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdCampaignInput {
  /// Returns a new [AdCampaignInput] instance.
  AdCampaignInput({
    required this.name,

    required this.platform,

    required this.country,

    this.segment,

    required this.dailyBudgetCents,

    required this.totalBudgetCents,

    required this.startsOn,

    required this.endsOn,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'platform', required: true, includeIfNull: false)
  final AdCampaignInputPlatformEnum platform;

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'segment', required: false, includeIfNull: false)
  final AdCampaignInputSegment? segment;

  // minimum: 100
  @JsonKey(name: r'daily_budget_cents', required: true, includeIfNull: false)
  final int dailyBudgetCents;

  // minimum: 100
  @JsonKey(name: r'total_budget_cents', required: true, includeIfNull: false)
  final int totalBudgetCents;

  @JsonKey(name: r'starts_on', required: true, includeIfNull: false)
  final DateTime startsOn;

  @JsonKey(name: r'ends_on', required: true, includeIfNull: false)
  final DateTime endsOn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdCampaignInput &&
          other.name == name &&
          other.platform == platform &&
          other.country == country &&
          other.segment == segment &&
          other.dailyBudgetCents == dailyBudgetCents &&
          other.totalBudgetCents == totalBudgetCents &&
          other.startsOn == startsOn &&
          other.endsOn == endsOn;

  @override
  int get hashCode =>
      name.hashCode +
      platform.hashCode +
      country.hashCode +
      segment.hashCode +
      dailyBudgetCents.hashCode +
      totalBudgetCents.hashCode +
      startsOn.hashCode +
      endsOn.hashCode;

  factory AdCampaignInput.fromJson(Map<String, dynamic> json) =>
      _$AdCampaignInputFromJson(json);

  Map<String, dynamic> toJson() => _$AdCampaignInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdCampaignInputPlatformEnum {
  @JsonValue(r'meta')
  meta(r'meta'),
  @JsonValue(r'tiktok')
  tiktok(r'tiktok'),
  @JsonValue(r'google')
  google(r'google');

  const AdCampaignInputPlatformEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

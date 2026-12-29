//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/locale.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ad_campaign_input_segment.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdCampaignInputSegment {
  /// Returns a new [AdCampaignInputSegment] instance.
  AdCampaignInputSegment({
    this.locales,

    this.goals,

    this.ageMin,

    this.ageMax,

    this.sex,
  });

  @JsonKey(name: r'locales', required: false, includeIfNull: false)
  final List<Locale>? locales;

  @JsonKey(name: r'goals', required: false, includeIfNull: false)
  final List<String>? goals;

  @JsonKey(name: r'age_min', required: false, includeIfNull: false)
  final int? ageMin;

  @JsonKey(name: r'age_max', required: false, includeIfNull: false)
  final int? ageMax;

  @JsonKey(name: r'sex', required: false, includeIfNull: false)
  final String? sex;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdCampaignInputSegment &&
          other.locales == locales &&
          other.goals == goals &&
          other.ageMin == ageMin &&
          other.ageMax == ageMax &&
          other.sex == sex;

  @override
  int get hashCode =>
      locales.hashCode +
      goals.hashCode +
      ageMin.hashCode +
      ageMax.hashCode +
      sex.hashCode;

  factory AdCampaignInputSegment.fromJson(Map<String, dynamic> json) =>
      _$AdCampaignInputSegmentFromJson(json);

  Map<String, dynamic> toJson() => _$AdCampaignInputSegmentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

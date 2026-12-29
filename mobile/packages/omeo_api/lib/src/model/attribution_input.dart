//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'attribution_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AttributionInput {
  /// Returns a new [AttributionInput] instance.
  AttributionInput({
    this.utmSource,

    this.utmMedium,

    this.utmCampaign,

    this.link,

    this.referrer,
  });

  @JsonKey(name: r'utm_source', required: false, includeIfNull: false)
  final String? utmSource;

  @JsonKey(name: r'utm_medium', required: false, includeIfNull: false)
  final String? utmMedium;

  @JsonKey(name: r'utm_campaign', required: false, includeIfNull: false)
  final String? utmCampaign;

  /// Identifiant du lien suivi (`omeo_link` du référent Play)
  @JsonKey(name: r'link', required: false, includeIfNull: false)
  final String? link;

  /// Référent brut du store
  @JsonKey(name: r'referrer', required: false, includeIfNull: false)
  final String? referrer;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttributionInput &&
          other.utmSource == utmSource &&
          other.utmMedium == utmMedium &&
          other.utmCampaign == utmCampaign &&
          other.link == link &&
          other.referrer == referrer;

  @override
  int get hashCode =>
      utmSource.hashCode +
      utmMedium.hashCode +
      utmCampaign.hashCode +
      link.hashCode +
      referrer.hashCode;

  factory AttributionInput.fromJson(Map<String, dynamic> json) =>
      _$AttributionInputFromJson(json);

  Map<String, dynamic> toJson() => _$AttributionInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

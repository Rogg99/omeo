//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/publication_channel.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_publication_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingPublicationInput {
  /// Returns a new [MarketingPublicationInput] instance.
  MarketingPublicationInput({
    required this.assetId,

    required this.channel,

    required this.scheduledAt,

    this.caption,

    this.country,

    this.variant,
  });

  @JsonKey(name: r'asset_id', required: true, includeIfNull: false)
  final String assetId;

  @JsonKey(name: r'channel', required: true, includeIfNull: false)
  final PublicationChannel channel;

  @JsonKey(name: r'scheduled_at', required: true, includeIfNull: false)
  final DateTime scheduledAt;

  @JsonKey(name: r'caption', required: false, includeIfNull: false)
  final String? caption;

  @JsonKey(name: r'country', required: false, includeIfNull: false)
  final String? country;

  @JsonKey(name: r'variant', required: false, includeIfNull: false)
  final MarketingPublicationInputVariantEnum? variant;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingPublicationInput &&
          other.assetId == assetId &&
          other.channel == channel &&
          other.scheduledAt == scheduledAt &&
          other.caption == caption &&
          other.country == country &&
          other.variant == variant;

  @override
  int get hashCode =>
      assetId.hashCode +
      channel.hashCode +
      scheduledAt.hashCode +
      caption.hashCode +
      country.hashCode +
      variant.hashCode;

  factory MarketingPublicationInput.fromJson(Map<String, dynamic> json) =>
      _$MarketingPublicationInputFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingPublicationInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MarketingPublicationInputVariantEnum {
  @JsonValue(r'a')
  a(r'a'),
  @JsonValue(r'b')
  b(r'b');

  const MarketingPublicationInputVariantEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

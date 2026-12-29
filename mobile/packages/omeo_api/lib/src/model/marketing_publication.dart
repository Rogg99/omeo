//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/publication_channel.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_publication.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingPublication {
  /// Returns a new [MarketingPublication] instance.
  MarketingPublication({
    required this.id,

    required this.assetId,

    required this.channel,

    required this.country,

    required this.caption,

    required this.variant,

    required this.scheduledAt,

    required this.publishedAt,

    required this.status,

    required this.error,

    required this.impressions,

    required this.clicks,

    required this.signups,

    required this.ctr,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'asset_id', required: true, includeIfNull: false)
  final String assetId;

  @JsonKey(name: r'channel', required: true, includeIfNull: false)
  final PublicationChannel channel;

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'caption', required: true, includeIfNull: false)
  final String caption;

  @JsonKey(name: r'variant', required: true, includeIfNull: false)
  final MarketingPublicationVariantEnum variant;

  @JsonKey(name: r'scheduled_at', required: true, includeIfNull: false)
  final DateTime scheduledAt;

  @JsonKey(name: r'published_at', required: true, includeIfNull: true)
  final DateTime? publishedAt;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final MarketingPublicationStatusEnum status;

  @JsonKey(name: r'error', required: true, includeIfNull: false)
  final String error;

  @JsonKey(name: r'impressions', required: true, includeIfNull: false)
  final int impressions;

  @JsonKey(name: r'clicks', required: true, includeIfNull: false)
  final int clicks;

  @JsonKey(name: r'signups', required: true, includeIfNull: false)
  final int signups;

  @JsonKey(name: r'ctr', required: true, includeIfNull: true)
  final num? ctr;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingPublication &&
          other.id == id &&
          other.assetId == assetId &&
          other.channel == channel &&
          other.country == country &&
          other.caption == caption &&
          other.variant == variant &&
          other.scheduledAt == scheduledAt &&
          other.publishedAt == publishedAt &&
          other.status == status &&
          other.error == error &&
          other.impressions == impressions &&
          other.clicks == clicks &&
          other.signups == signups &&
          other.ctr == ctr;

  @override
  int get hashCode =>
      id.hashCode +
      assetId.hashCode +
      channel.hashCode +
      country.hashCode +
      caption.hashCode +
      variant.hashCode +
      scheduledAt.hashCode +
      (publishedAt == null ? 0 : publishedAt.hashCode) +
      status.hashCode +
      error.hashCode +
      impressions.hashCode +
      clicks.hashCode +
      signups.hashCode +
      (ctr == null ? 0 : ctr.hashCode);

  factory MarketingPublication.fromJson(Map<String, dynamic> json) =>
      _$MarketingPublicationFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingPublicationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MarketingPublicationVariantEnum {
  @JsonValue(r'a')
  a(r'a'),
  @JsonValue(r'b')
  b(r'b');

  const MarketingPublicationVariantEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MarketingPublicationStatusEnum {
  @JsonValue(r'scheduled')
  scheduled(r'scheduled'),
  @JsonValue(r'published')
  published(r'published'),
  @JsonValue(r'failed')
  failed(r'failed'),
  @JsonValue(r'canceled')
  canceled(r'canceled');

  const MarketingPublicationStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

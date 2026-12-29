//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tracked_link.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TrackedLink {
  /// Returns a new [TrackedLink] instance.
  TrackedLink({
    required this.id,

    required this.slug,

    required this.targetUrl,

    required this.source_,

    required this.medium,

    required this.campaign,

    required this.clicks,

    required this.signups,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'target_url', required: true, includeIfNull: false)
  final String targetUrl;

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final String source_;

  @JsonKey(name: r'medium', required: true, includeIfNull: false)
  final String medium;

  @JsonKey(name: r'campaign', required: true, includeIfNull: false)
  final String campaign;

  @JsonKey(name: r'clicks', required: true, includeIfNull: false)
  final int clicks;

  @JsonKey(name: r'signups', required: true, includeIfNull: false)
  final int signups;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackedLink &&
          other.id == id &&
          other.slug == slug &&
          other.targetUrl == targetUrl &&
          other.source_ == source_ &&
          other.medium == medium &&
          other.campaign == campaign &&
          other.clicks == clicks &&
          other.signups == signups;

  @override
  int get hashCode =>
      id.hashCode +
      slug.hashCode +
      targetUrl.hashCode +
      source_.hashCode +
      medium.hashCode +
      campaign.hashCode +
      clicks.hashCode +
      signups.hashCode;

  factory TrackedLink.fromJson(Map<String, dynamic> json) =>
      _$TrackedLinkFromJson(json);

  Map<String, dynamic> toJson() => _$TrackedLinkToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

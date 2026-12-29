//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_create_tracked_link_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminCreateTrackedLinkRequest {
  /// Returns a new [AdminCreateTrackedLinkRequest] instance.
  AdminCreateTrackedLinkRequest({
    required this.targetUrl,

    required this.utmSource,

    required this.utmMedium,

    this.utmCampaign,
  });

  @JsonKey(name: r'target_url', required: true, includeIfNull: false)
  final String targetUrl;

  @JsonKey(name: r'utm_source', required: true, includeIfNull: false)
  final String utmSource;

  @JsonKey(name: r'utm_medium', required: true, includeIfNull: false)
  final String utmMedium;

  @JsonKey(name: r'utm_campaign', required: false, includeIfNull: false)
  final String? utmCampaign;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminCreateTrackedLinkRequest &&
          other.targetUrl == targetUrl &&
          other.utmSource == utmSource &&
          other.utmMedium == utmMedium &&
          other.utmCampaign == utmCampaign;

  @override
  int get hashCode =>
      targetUrl.hashCode +
      utmSource.hashCode +
      utmMedium.hashCode +
      utmCampaign.hashCode;

  factory AdminCreateTrackedLinkRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminCreateTrackedLinkRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdminCreateTrackedLinkRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

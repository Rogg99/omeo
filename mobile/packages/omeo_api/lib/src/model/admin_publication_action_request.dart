//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_publication_action_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminPublicationActionRequest {
  /// Returns a new [AdminPublicationActionRequest] instance.
  AdminPublicationActionRequest({
    required this.action,

    this.externalId,

    this.impressions,
  });

  @JsonKey(name: r'action', required: true, includeIfNull: false)
  final AdminPublicationActionRequestActionEnum action;

  @JsonKey(name: r'external_id', required: false, includeIfNull: false)
  final String? externalId;

  // minimum: 0
  @JsonKey(name: r'impressions', required: false, includeIfNull: false)
  final int? impressions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminPublicationActionRequest &&
          other.action == action &&
          other.externalId == externalId &&
          other.impressions == impressions;

  @override
  int get hashCode =>
      action.hashCode + externalId.hashCode + impressions.hashCode;

  factory AdminPublicationActionRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminPublicationActionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdminPublicationActionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminPublicationActionRequestActionEnum {
  @JsonValue(r'published')
  published(r'published'),
  @JsonValue(r'metrics')
  metrics(r'metrics'),
  @JsonValue(r'cancel')
  cancel(r'cancel');

  const AdminPublicationActionRequestActionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

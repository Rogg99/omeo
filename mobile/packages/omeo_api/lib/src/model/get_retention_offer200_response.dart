//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/retention_offer.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'get_retention_offer200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GetRetentionOffer200Response {
  /// Returns a new [GetRetentionOffer200Response] instance.
  GetRetentionOffer200Response({required this.offer});

  @JsonKey(name: r'offer', required: true, includeIfNull: true)
  final RetentionOffer? offer;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GetRetentionOffer200Response && other.offer == offer;

  @override
  int get hashCode => (offer == null ? 0 : offer.hashCode);

  factory GetRetentionOffer200Response.fromJson(Map<String, dynamic> json) =>
      _$GetRetentionOffer200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GetRetentionOffer200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/marketing_moment.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_list_moments200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminListMoments200Response {
  /// Returns a new [AdminListMoments200Response] instance.
  AdminListMoments200Response({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<MarketingMoment> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminListMoments200Response && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory AdminListMoments200Response.fromJson(Map<String, dynamic> json) =>
      _$AdminListMoments200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminListMoments200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

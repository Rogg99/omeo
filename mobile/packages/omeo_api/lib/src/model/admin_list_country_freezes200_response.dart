//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/marketing_freeze.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_list_country_freezes200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminListCountryFreezes200Response {
  /// Returns a new [AdminListCountryFreezes200Response] instance.
  AdminListCountryFreezes200Response({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<MarketingFreeze> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminListCountryFreezes200Response && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory AdminListCountryFreezes200Response.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminListCountryFreezes200ResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminListCountryFreezes200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

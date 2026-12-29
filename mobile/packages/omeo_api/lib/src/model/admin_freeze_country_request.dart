//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_freeze_country_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminFreezeCountryRequest {
  /// Returns a new [AdminFreezeCountryRequest] instance.
  AdminFreezeCountryRequest({required this.country, required this.reason});

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminFreezeCountryRequest &&
          other.country == country &&
          other.reason == reason;

  @override
  int get hashCode => country.hashCode + reason.hashCode;

  factory AdminFreezeCountryRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminFreezeCountryRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdminFreezeCountryRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

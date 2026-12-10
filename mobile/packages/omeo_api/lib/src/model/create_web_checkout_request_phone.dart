//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_web_checkout_request_phone.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateWebCheckoutRequestPhone {
  /// Returns a new [CreateWebCheckoutRequestPhone] instance.
  CreateWebCheckoutRequestPhone({
    required this.number,

    required this.countryCode,
  });

  @JsonKey(name: r'number', required: true, includeIfNull: false)
  final String number;

  /// Pays ISO 3166-1 alpha-2
  @JsonKey(name: r'country_code', required: true, includeIfNull: false)
  final String countryCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateWebCheckoutRequestPhone &&
          other.number == number &&
          other.countryCode == countryCode;

  @override
  int get hashCode => number.hashCode + countryCode.hashCode;

  factory CreateWebCheckoutRequestPhone.fromJson(Map<String, dynamic> json) =>
      _$CreateWebCheckoutRequestPhoneFromJson(json);

  Map<String, dynamic> toJson() => _$CreateWebCheckoutRequestPhoneToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

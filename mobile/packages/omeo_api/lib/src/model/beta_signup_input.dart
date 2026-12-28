//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'beta_signup_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BetaSignupInput {
  /// Returns a new [BetaSignupInput] instance.
  BetaSignupInput({
    required this.email,

    this.name,

    required this.platform,

    this.country,

    required this.consent,

    this.captcha,
  });

  @JsonKey(name: r'email', required: true, includeIfNull: false)
  final String email;

  @JsonKey(name: r'name', required: false, includeIfNull: false)
  final String? name;

  @JsonKey(name: r'platform', required: true, includeIfNull: false)
  final BetaSignupInputPlatformEnum platform;

  @JsonKey(name: r'country', required: false, includeIfNull: false)
  final String? country;

  /// Accepte de recevoir les emails du programme bêta (toujours true, 400 sinon)
  @JsonKey(name: r'consent', required: true, includeIfNull: false)
  final bool consent;

  @JsonKey(name: r'captcha', required: false, includeIfNull: false)
  final String? captcha;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BetaSignupInput &&
          other.email == email &&
          other.name == name &&
          other.platform == platform &&
          other.country == country &&
          other.consent == consent &&
          other.captcha == captcha;

  @override
  int get hashCode =>
      email.hashCode +
      name.hashCode +
      platform.hashCode +
      country.hashCode +
      consent.hashCode +
      captcha.hashCode;

  factory BetaSignupInput.fromJson(Map<String, dynamic> json) =>
      _$BetaSignupInputFromJson(json);

  Map<String, dynamic> toJson() => _$BetaSignupInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum BetaSignupInputPlatformEnum {
  @JsonValue(r'android')
  android(r'android'),
  @JsonValue(r'ios')
  ios(r'ios');

  const BetaSignupInputPlatformEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

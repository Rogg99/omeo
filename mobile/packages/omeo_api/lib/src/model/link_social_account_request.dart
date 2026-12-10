//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'link_social_account_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LinkSocialAccountRequest {
  /// Returns a new [LinkSocialAccountRequest] instance.
  LinkSocialAccountRequest({
    required this.provider,

    required this.idToken,

    this.nonce,
  });

  @JsonKey(name: r'provider', required: true, includeIfNull: false)
  final LinkSocialAccountRequestProviderEnum provider;

  @JsonKey(name: r'id_token', required: true, includeIfNull: false)
  final String idToken;

  /// Apple
  @JsonKey(name: r'nonce', required: false, includeIfNull: false)
  final String? nonce;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LinkSocialAccountRequest &&
          other.provider == provider &&
          other.idToken == idToken &&
          other.nonce == nonce;

  @override
  int get hashCode => provider.hashCode + idToken.hashCode + nonce.hashCode;

  factory LinkSocialAccountRequest.fromJson(Map<String, dynamic> json) =>
      _$LinkSocialAccountRequestFromJson(json);

  Map<String, dynamic> toJson() => _$LinkSocialAccountRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum LinkSocialAccountRequestProviderEnum {
  @JsonValue(r'google')
  google(r'google'),
  @JsonValue(r'apple')
  apple(r'apple');

  const LinkSocialAccountRequestProviderEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

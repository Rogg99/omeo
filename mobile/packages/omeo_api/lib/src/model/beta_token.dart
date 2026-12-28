//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'beta_token.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BetaToken {
  /// Returns a new [BetaToken] instance.
  BetaToken({required this.token});

  @JsonKey(name: r'token', required: true, includeIfNull: false)
  final String token;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is BetaToken && other.token == token;

  @override
  int get hashCode => token.hashCode;

  factory BetaToken.fromJson(Map<String, dynamic> json) =>
      _$BetaTokenFromJson(json);

  Map<String, dynamic> toJson() => _$BetaTokenToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

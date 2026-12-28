//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/beta_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'confirm_beta_signup200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConfirmBetaSignup200Response {
  /// Returns a new [ConfirmBetaSignup200Response] instance.
  ConfirmBetaSignup200Response({required this.status});

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final BetaStatus status;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfirmBetaSignup200Response && other.status == status;

  @override
  int get hashCode => status.hashCode;

  factory ConfirmBetaSignup200Response.fromJson(Map<String, dynamic> json) =>
      _$ConfirmBetaSignup200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConfirmBetaSignup200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_send_beta_release200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminSendBetaRelease200Response {
  /// Returns a new [AdminSendBetaRelease200Response] instance.
  AdminSendBetaRelease200Response({required this.sent});

  @JsonKey(name: r'sent', required: true, includeIfNull: false)
  final int sent;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminSendBetaRelease200Response && other.sent == sent;

  @override
  int get hashCode => sent.hashCode;

  factory AdminSendBetaRelease200Response.fromJson(Map<String, dynamic> json) =>
      _$AdminSendBetaRelease200ResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminSendBetaRelease200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

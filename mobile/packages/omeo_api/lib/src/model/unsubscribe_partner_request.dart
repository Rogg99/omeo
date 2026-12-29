//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'unsubscribe_partner_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UnsubscribePartnerRequest {
  /// Returns a new [UnsubscribePartnerRequest] instance.
  UnsubscribePartnerRequest({required this.token});

  @JsonKey(name: r'token', required: true, includeIfNull: false)
  final String token;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnsubscribePartnerRequest && other.token == token;

  @override
  int get hashCode => token.hashCode;

  factory UnsubscribePartnerRequest.fromJson(Map<String, dynamic> json) =>
      _$UnsubscribePartnerRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UnsubscribePartnerRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

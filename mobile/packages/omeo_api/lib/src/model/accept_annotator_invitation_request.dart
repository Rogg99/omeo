//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'accept_annotator_invitation_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AcceptAnnotatorInvitationRequest {
  /// Returns a new [AcceptAnnotatorInvitationRequest] instance.
  AcceptAnnotatorInvitationRequest({required this.code});

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AcceptAnnotatorInvitationRequest && other.code == code;

  @override
  int get hashCode => code.hashCode;

  factory AcceptAnnotatorInvitationRequest.fromJson(
    Map<String, dynamic> json,
  ) => _$AcceptAnnotatorInvitationRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AcceptAnnotatorInvitationRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

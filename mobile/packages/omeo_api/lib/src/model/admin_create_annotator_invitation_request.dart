//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_create_annotator_invitation_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminCreateAnnotatorInvitationRequest {
  /// Returns a new [AdminCreateAnnotatorInvitationRequest] instance.
  AdminCreateAnnotatorInvitationRequest({required this.country, this.note});

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminCreateAnnotatorInvitationRequest &&
          other.country == country &&
          other.note == note;

  @override
  int get hashCode => country.hashCode + note.hashCode;

  factory AdminCreateAnnotatorInvitationRequest.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminCreateAnnotatorInvitationRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminCreateAnnotatorInvitationRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_annotator_invitation.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnnotatorInvitation {
  /// Returns a new [AdminAnnotatorInvitation] instance.
  AdminAnnotatorInvitation({
    required this.id,

    required this.country,

    required this.note,

    required this.state,

    required this.invitedBy,

    required this.acceptedBy,

    required this.expiresAt,

    required this.acceptedAt,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'note', required: true, includeIfNull: false)
  final String note;

  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final AdminAnnotatorInvitationStateEnum state;

  @JsonKey(name: r'invited_by', required: true, includeIfNull: true)
  final String? invitedBy;

  @JsonKey(name: r'accepted_by', required: true, includeIfNull: true)
  final String? acceptedBy;

  @JsonKey(name: r'expires_at', required: true, includeIfNull: false)
  final DateTime expiresAt;

  @JsonKey(name: r'accepted_at', required: true, includeIfNull: true)
  final DateTime? acceptedAt;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnnotatorInvitation &&
          other.id == id &&
          other.country == country &&
          other.note == note &&
          other.state == state &&
          other.invitedBy == invitedBy &&
          other.acceptedBy == acceptedBy &&
          other.expiresAt == expiresAt &&
          other.acceptedAt == acceptedAt &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      country.hashCode +
      note.hashCode +
      state.hashCode +
      (invitedBy == null ? 0 : invitedBy.hashCode) +
      (acceptedBy == null ? 0 : acceptedBy.hashCode) +
      expiresAt.hashCode +
      (acceptedAt == null ? 0 : acceptedAt.hashCode) +
      createdAt.hashCode;

  factory AdminAnnotatorInvitation.fromJson(Map<String, dynamic> json) =>
      _$AdminAnnotatorInvitationFromJson(json);

  Map<String, dynamic> toJson() => _$AdminAnnotatorInvitationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminAnnotatorInvitationStateEnum {
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'accepted')
  accepted(r'accepted'),
  @JsonValue(r'revoked')
  revoked(r'revoked'),
  @JsonValue(r'expired')
  expired(r'expired');

  const AdminAnnotatorInvitationStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

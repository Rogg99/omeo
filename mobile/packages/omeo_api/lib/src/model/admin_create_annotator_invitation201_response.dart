//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_create_annotator_invitation201_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminCreateAnnotatorInvitation201Response {
  /// Returns a new [AdminCreateAnnotatorInvitation201Response] instance.
  AdminCreateAnnotatorInvitation201Response({
    required this.id,

    required this.country,

    required this.note,

    required this.state,

    required this.invitedBy,

    required this.acceptedBy,

    required this.expiresAt,

    required this.acceptedAt,

    required this.createdAt,

    required this.code,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'note', required: true, includeIfNull: false)
  final String note;

  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final AdminCreateAnnotatorInvitation201ResponseStateEnum state;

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

  /// Code à usage unique, valable 14 jours
  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminCreateAnnotatorInvitation201Response &&
          other.id == id &&
          other.country == country &&
          other.note == note &&
          other.state == state &&
          other.invitedBy == invitedBy &&
          other.acceptedBy == acceptedBy &&
          other.expiresAt == expiresAt &&
          other.acceptedAt == acceptedAt &&
          other.createdAt == createdAt &&
          other.code == code;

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
      createdAt.hashCode +
      code.hashCode;

  factory AdminCreateAnnotatorInvitation201Response.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminCreateAnnotatorInvitation201ResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminCreateAnnotatorInvitation201ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminCreateAnnotatorInvitation201ResponseStateEnum {
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'accepted')
  accepted(r'accepted'),
  @JsonValue(r'revoked')
  revoked(r'revoked'),
  @JsonValue(r'expired')
  expired(r'expired');

  const AdminCreateAnnotatorInvitation201ResponseStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

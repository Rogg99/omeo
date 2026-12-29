//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_annotator_status_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnnotatorStatusInput {
  /// Returns a new [AdminAnnotatorStatusInput] instance.
  AdminAnnotatorStatusInput({required this.action, required this.reason});

  @JsonKey(name: r'action', required: true, includeIfNull: false)
  final AdminAnnotatorStatusInputActionEnum action;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnnotatorStatusInput &&
          other.action == action &&
          other.reason == reason;

  @override
  int get hashCode => action.hashCode + reason.hashCode;

  factory AdminAnnotatorStatusInput.fromJson(Map<String, dynamic> json) =>
      _$AdminAnnotatorStatusInputFromJson(json);

  Map<String, dynamic> toJson() => _$AdminAnnotatorStatusInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminAnnotatorStatusInputActionEnum {
  @JsonValue(r'retrain')
  retrain(r'retrain'),
  @JsonValue(r'suspend')
  suspend(r'suspend'),
  @JsonValue(r'reactivate')
  reactivate(r'reactivate'),
  @JsonValue(r'grant_validator')
  grantValidator(r'grant_validator'),
  @JsonValue(r'revoke_validator')
  revokeValidator(r'revoke_validator');

  const AdminAnnotatorStatusInputActionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

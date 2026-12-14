//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_moderate_blog_comment_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminModerateBlogCommentRequest {
  /// Returns a new [AdminModerateBlogCommentRequest] instance.
  AdminModerateBlogCommentRequest({required this.action, this.reason});

  @JsonKey(name: r'action', required: true, includeIfNull: false)
  final AdminModerateBlogCommentRequestActionEnum action;

  @JsonKey(name: r'reason', required: false, includeIfNull: false)
  final String? reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminModerateBlogCommentRequest &&
          other.action == action &&
          other.reason == reason;

  @override
  int get hashCode => action.hashCode + reason.hashCode;

  factory AdminModerateBlogCommentRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminModerateBlogCommentRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminModerateBlogCommentRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminModerateBlogCommentRequestActionEnum {
  @JsonValue(r'approve')
  approve(r'approve'),
  @JsonValue(r'hide')
  hide_(r'hide'),
  @JsonValue(r'delete')
  delete(r'delete');

  const AdminModerateBlogCommentRequestActionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

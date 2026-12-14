//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_blog_topic_action_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBlogTopicActionRequest {
  /// Returns a new [AdminBlogTopicActionRequest] instance.
  AdminBlogTopicActionRequest({required this.action, this.reason});

  @JsonKey(name: r'action', required: true, includeIfNull: false)
  final AdminBlogTopicActionRequestActionEnum action;

  @JsonKey(name: r'reason', required: false, includeIfNull: false)
  final String? reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminBlogTopicActionRequest &&
          other.action == action &&
          other.reason == reason;

  @override
  int get hashCode => action.hashCode + reason.hashCode;

  factory AdminBlogTopicActionRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminBlogTopicActionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBlogTopicActionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminBlogTopicActionRequestActionEnum {
  @JsonValue(r'reject')
  reject(r'reject'),
  @JsonValue(r'restore')
  restore(r'restore'),
  @JsonValue(r'done')
  done(r'done'),
  @JsonValue(r'delete')
  delete(r'delete');

  const AdminBlogTopicActionRequestActionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

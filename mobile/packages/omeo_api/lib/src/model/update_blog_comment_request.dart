//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_blog_comment_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateBlogCommentRequest {
  /// Returns a new [UpdateBlogCommentRequest] instance.
  UpdateBlogCommentRequest({required this.body});

  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final String body;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateBlogCommentRequest && other.body == body;

  @override
  int get hashCode => body.hashCode;

  factory UpdateBlogCommentRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateBlogCommentRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateBlogCommentRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

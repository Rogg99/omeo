//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_blog_comment_row_author.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBlogCommentRowAuthor {
  /// Returns a new [AdminBlogCommentRowAuthor] instance.
  AdminBlogCommentRowAuthor({
    required this.id,

    required this.name,

    required this.email,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'email', required: true, includeIfNull: false)
  final String email;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminBlogCommentRowAuthor &&
          other.id == id &&
          other.name == name &&
          other.email == email;

  @override
  int get hashCode => id.hashCode + name.hashCode + email.hashCode;

  factory AdminBlogCommentRowAuthor.fromJson(Map<String, dynamic> json) =>
      _$AdminBlogCommentRowAuthorFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBlogCommentRowAuthorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

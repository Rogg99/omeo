//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_comment_author.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogCommentAuthor {
  /// Returns a new [BlogCommentAuthor] instance.
  BlogCommentAuthor({required this.name, required this.initials});

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'initials', required: true, includeIfNull: false)
  final String initials;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogCommentAuthor &&
          other.name == name &&
          other.initials == initials;

  @override
  int get hashCode => name.hashCode + initials.hashCode;

  factory BlogCommentAuthor.fromJson(Map<String, dynamic> json) =>
      _$BlogCommentAuthorFromJson(json);

  Map<String, dynamic> toJson() => _$BlogCommentAuthorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

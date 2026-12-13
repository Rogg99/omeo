//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_blog_comment_row_article.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBlogCommentRowArticle {
  /// Returns a new [AdminBlogCommentRowArticle] instance.
  AdminBlogCommentRowArticle({
    required this.id,

    required this.title,

    required this.slug,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminBlogCommentRowArticle &&
          other.id == id &&
          other.title == title &&
          other.slug == slug;

  @override
  int get hashCode => id.hashCode + title.hashCode + slug.hashCode;

  factory AdminBlogCommentRowArticle.fromJson(Map<String, dynamic> json) =>
      _$AdminBlogCommentRowArticleFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBlogCommentRowArticleToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

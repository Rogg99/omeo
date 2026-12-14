//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_blog_topic_article.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBlogTopicArticle {
  /// Returns a new [AdminBlogTopicArticle] instance.
  AdminBlogTopicArticle({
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
      other is AdminBlogTopicArticle &&
          other.id == id &&
          other.title == title &&
          other.slug == slug;

  @override
  int get hashCode => id.hashCode + title.hashCode + slug.hashCode;

  factory AdminBlogTopicArticle.fromJson(Map<String, dynamic> json) =>
      _$AdminBlogTopicArticleFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBlogTopicArticleToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

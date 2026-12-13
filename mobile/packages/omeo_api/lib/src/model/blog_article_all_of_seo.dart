//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_article_all_of_seo.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogArticleAllOfSeo {
  /// Returns a new [BlogArticleAllOfSeo] instance.
  BlogArticleAllOfSeo({
    required this.title,

    required this.description,

    required this.keyword,
  });

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final String description;

  @JsonKey(name: r'keyword', required: true, includeIfNull: false)
  final String keyword;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogArticleAllOfSeo &&
          other.title == title &&
          other.description == description &&
          other.keyword == keyword;

  @override
  int get hashCode => title.hashCode + description.hashCode + keyword.hashCode;

  factory BlogArticleAllOfSeo.fromJson(Map<String, dynamic> json) =>
      _$BlogArticleAllOfSeoFromJson(json);

  Map<String, dynamic> toJson() => _$BlogArticleAllOfSeoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

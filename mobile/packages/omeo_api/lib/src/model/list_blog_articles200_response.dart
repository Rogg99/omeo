//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/blog_article_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'list_blog_articles200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ListBlogArticles200Response {
  /// Returns a new [ListBlogArticles200Response] instance.
  ListBlogArticles200Response({
    required this.results,

    required this.nextCursor,
  });

  @JsonKey(name: r'results', required: true, includeIfNull: false)
  final List<BlogArticleSummary> results;

  @JsonKey(name: r'next_cursor', required: true, includeIfNull: true)
  final String? nextCursor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListBlogArticles200Response &&
          other.results == results &&
          other.nextCursor == nextCursor;

  @override
  int get hashCode =>
      results.hashCode + (nextCursor == null ? 0 : nextCursor.hashCode);

  factory ListBlogArticles200Response.fromJson(Map<String, dynamic> json) =>
      _$ListBlogArticles200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ListBlogArticles200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

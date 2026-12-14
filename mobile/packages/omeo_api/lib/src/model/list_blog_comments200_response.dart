//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/blog_comment.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'list_blog_comments200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ListBlogComments200Response {
  /// Returns a new [ListBlogComments200Response] instance.
  ListBlogComments200Response({
    required this.results,

    required this.nextCursor,

    required this.commentsCount,
  });

  @JsonKey(name: r'results', required: true, includeIfNull: false)
  final List<BlogComment> results;

  @JsonKey(name: r'next_cursor', required: true, includeIfNull: true)
  final String? nextCursor;

  // minimum: 0
  @JsonKey(name: r'comments_count', required: true, includeIfNull: false)
  final int commentsCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListBlogComments200Response &&
          other.results == results &&
          other.nextCursor == nextCursor &&
          other.commentsCount == commentsCount;

  @override
  int get hashCode =>
      results.hashCode +
      (nextCursor == null ? 0 : nextCursor.hashCode) +
      commentsCount.hashCode;

  factory ListBlogComments200Response.fromJson(Map<String, dynamic> json) =>
      _$ListBlogComments200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ListBlogComments200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

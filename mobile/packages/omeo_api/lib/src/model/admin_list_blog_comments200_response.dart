//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/admin_list_blog_comments200_response_all_of_counts.dart';
import 'package:omeo_api/src/model/admin_blog_comment_row.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_list_blog_comments200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminListBlogComments200Response {
  /// Returns a new [AdminListBlogComments200Response] instance.
  AdminListBlogComments200Response({
    required this.results,

    required this.count,

    required this.page,

    required this.pageSize,

    required this.counts,
  });

  @JsonKey(name: r'results', required: true, includeIfNull: false)
  final List<AdminBlogCommentRow> results;

  @JsonKey(name: r'count', required: true, includeIfNull: false)
  final int count;

  @JsonKey(name: r'page', required: true, includeIfNull: false)
  final int page;

  @JsonKey(name: r'page_size', required: true, includeIfNull: false)
  final int pageSize;

  @JsonKey(name: r'counts', required: true, includeIfNull: false)
  final AdminListBlogComments200ResponseAllOfCounts counts;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminListBlogComments200Response &&
          other.results == results &&
          other.count == count &&
          other.page == page &&
          other.pageSize == pageSize &&
          other.counts == counts;

  @override
  int get hashCode =>
      results.hashCode +
      count.hashCode +
      page.hashCode +
      pageSize.hashCode +
      counts.hashCode;

  factory AdminListBlogComments200Response.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminListBlogComments200ResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminListBlogComments200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

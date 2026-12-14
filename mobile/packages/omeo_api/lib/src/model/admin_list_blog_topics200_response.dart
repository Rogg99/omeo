//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/admin_blog_topic.dart';
import 'package:omeo_api/src/model/admin_list_blog_topics200_response_all_of_counts.dart';
import 'package:omeo_api/src/model/admin_blog_topic_pillar.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_list_blog_topics200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminListBlogTopics200Response {
  /// Returns a new [AdminListBlogTopics200Response] instance.
  AdminListBlogTopics200Response({
    required this.results,

    required this.count,

    required this.page,

    required this.pageSize,

    required this.counts,

    required this.pillars,
  });

  @JsonKey(name: r'results', required: true, includeIfNull: false)
  final List<AdminBlogTopic> results;

  @JsonKey(name: r'count', required: true, includeIfNull: false)
  final int count;

  @JsonKey(name: r'page', required: true, includeIfNull: false)
  final int page;

  @JsonKey(name: r'page_size', required: true, includeIfNull: false)
  final int pageSize;

  @JsonKey(name: r'counts', required: true, includeIfNull: false)
  final AdminListBlogTopics200ResponseAllOfCounts counts;

  @JsonKey(name: r'pillars', required: true, includeIfNull: false)
  final List<AdminBlogTopicPillar> pillars;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminListBlogTopics200Response &&
          other.results == results &&
          other.count == count &&
          other.page == page &&
          other.pageSize == pageSize &&
          other.counts == counts &&
          other.pillars == pillars;

  @override
  int get hashCode =>
      results.hashCode +
      count.hashCode +
      page.hashCode +
      pageSize.hashCode +
      counts.hashCode +
      pillars.hashCode;

  factory AdminListBlogTopics200Response.fromJson(Map<String, dynamic> json) =>
      _$AdminListBlogTopics200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminListBlogTopics200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

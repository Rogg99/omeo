//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_create_blog_topic_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminCreateBlogTopicRequest {
  /// Returns a new [AdminCreateBlogTopicRequest] instance.
  AdminCreateBlogTopicRequest({
    required this.title,

    this.keyword,

    required this.pillarId,
  });

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'keyword', required: false, includeIfNull: false)
  final String? keyword;

  @JsonKey(name: r'pillar_id', required: true, includeIfNull: false)
  final String pillarId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminCreateBlogTopicRequest &&
          other.title == title &&
          other.keyword == keyword &&
          other.pillarId == pillarId;

  @override
  int get hashCode => title.hashCode + keyword.hashCode + pillarId.hashCode;

  factory AdminCreateBlogTopicRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminCreateBlogTopicRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdminCreateBlogTopicRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/admin_blog_topic_article.dart';
import 'package:omeo_api/src/model/admin_blog_topic_pillar.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_blog_topic.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBlogTopic {
  /// Returns a new [AdminBlogTopic] instance.
  AdminBlogTopic({
    required this.id,

    required this.title,

    required this.keyword,

    required this.pillar,

    required this.status,

    required this.note,

    required this.attempts,

    required this.sourcesCount,

    required this.refreshOf,

    required this.article,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'keyword', required: true, includeIfNull: false)
  final String keyword;

  @JsonKey(name: r'pillar', required: true, includeIfNull: false)
  final AdminBlogTopicPillar pillar;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AdminBlogTopicStatusEnum status;

  /// Motif d'échec ou de rejet, ou baisse de clics pour une mise à jour
  @JsonKey(name: r'note', required: true, includeIfNull: false)
  final String note;

  // minimum: 0
  @JsonKey(name: r'attempts', required: true, includeIfNull: false)
  final int attempts;

  // minimum: 0
  @JsonKey(name: r'sources_count', required: true, includeIfNull: false)
  final int sourcesCount;

  /// Article publié à mettre à jour
  @JsonKey(name: r'refresh_of', required: true, includeIfNull: true)
  final AdminBlogTopicArticle? refreshOf;

  /// Brouillon ou article rédigé par le bot
  @JsonKey(name: r'article', required: true, includeIfNull: true)
  final AdminBlogTopicArticle? article;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminBlogTopic &&
          other.id == id &&
          other.title == title &&
          other.keyword == keyword &&
          other.pillar == pillar &&
          other.status == status &&
          other.note == note &&
          other.attempts == attempts &&
          other.sourcesCount == sourcesCount &&
          other.refreshOf == refreshOf &&
          other.article == article &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      title.hashCode +
      keyword.hashCode +
      pillar.hashCode +
      status.hashCode +
      note.hashCode +
      attempts.hashCode +
      sourcesCount.hashCode +
      (refreshOf == null ? 0 : refreshOf.hashCode) +
      (article == null ? 0 : article.hashCode) +
      createdAt.hashCode;

  factory AdminBlogTopic.fromJson(Map<String, dynamic> json) =>
      _$AdminBlogTopicFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBlogTopicToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminBlogTopicStatusEnum {
  @JsonValue(r'idea')
  idea(r'idea'),
  @JsonValue(r'drafting')
  drafting(r'drafting'),
  @JsonValue(r'review')
  review(r'review'),
  @JsonValue(r'published')
  published(r'published'),
  @JsonValue(r'rejected')
  rejected(r'rejected');

  const AdminBlogTopicStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

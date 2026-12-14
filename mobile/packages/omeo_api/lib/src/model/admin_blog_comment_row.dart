//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/admin_blog_comment_row_article.dart';
import 'package:omeo_api/src/model/admin_blog_comment_row_author.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_blog_comment_row.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBlogCommentRow {
  /// Returns a new [AdminBlogCommentRow] instance.
  AdminBlogCommentRow({
    required this.id,

    required this.article,

    required this.parentId,

    required this.author,

    required this.body,

    required this.status,

    required this.moderationReason,

    required this.reportsCount,

    required this.reportReasons,

    required this.likesCount,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'article', required: true, includeIfNull: false)
  final AdminBlogCommentRowArticle article;

  @JsonKey(name: r'parent_id', required: true, includeIfNull: true)
  final String? parentId;

  @JsonKey(name: r'author', required: true, includeIfNull: true)
  final AdminBlogCommentRowAuthor? author;

  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final String body;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AdminBlogCommentRowStatusEnum status;

  @JsonKey(name: r'moderation_reason', required: true, includeIfNull: false)
  final String moderationReason;

  // minimum: 0
  @JsonKey(name: r'reports_count', required: true, includeIfNull: false)
  final int reportsCount;

  @JsonKey(name: r'report_reasons', required: true, includeIfNull: false)
  final Map<String, int> reportReasons;

  // minimum: 0
  @JsonKey(name: r'likes_count', required: true, includeIfNull: false)
  final int likesCount;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminBlogCommentRow &&
          other.id == id &&
          other.article == article &&
          other.parentId == parentId &&
          other.author == author &&
          other.body == body &&
          other.status == status &&
          other.moderationReason == moderationReason &&
          other.reportsCount == reportsCount &&
          other.reportReasons == reportReasons &&
          other.likesCount == likesCount &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      article.hashCode +
      (parentId == null ? 0 : parentId.hashCode) +
      (author == null ? 0 : author.hashCode) +
      body.hashCode +
      status.hashCode +
      moderationReason.hashCode +
      reportsCount.hashCode +
      reportReasons.hashCode +
      likesCount.hashCode +
      createdAt.hashCode;

  factory AdminBlogCommentRow.fromJson(Map<String, dynamic> json) =>
      _$AdminBlogCommentRowFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBlogCommentRowToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminBlogCommentRowStatusEnum {
  @JsonValue(r'visible')
  visible(r'visible'),
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'hidden')
  hidden(r'hidden');

  const AdminBlogCommentRowStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

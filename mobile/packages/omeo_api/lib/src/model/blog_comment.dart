//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/blog_comment_author.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_comment.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogComment {
  /// Returns a new [BlogComment] instance.
  BlogComment({
    required this.id,

    required this.parentId,

    required this.author,

    required this.body,

    required this.status,

    required this.isMine,

    required this.liked,

    required this.likesCount,

    required this.repliesCount,

    required this.replyToName,

    required this.edited,

    required this.canEdit,

    required this.createdAt,

    this.replies,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'parent_id', required: true, includeIfNull: true)
  final String? parentId;

  /// null si supprimé
  @JsonKey(name: r'author', required: true, includeIfNull: true)
  final BlogCommentAuthor? author;

  /// Texte brut ; vide si supprimé
  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final String body;

  /// `pending` : visible de son auteur seulement
  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final BlogCommentStatusEnum status;

  @JsonKey(name: r'is_mine', required: true, includeIfNull: false)
  final bool isMine;

  @JsonKey(name: r'liked', required: true, includeIfNull: false)
  final bool liked;

  // minimum: 0
  @JsonKey(name: r'likes_count', required: true, includeIfNull: false)
  final int likesCount;

  // minimum: 0
  @JsonKey(name: r'replies_count', required: true, includeIfNull: false)
  final int repliesCount;

  /// Personne mentionnée (réponse à une réponse)
  @JsonKey(name: r'reply_to_name', required: true, includeIfNull: true)
  final String? replyToName;

  @JsonKey(name: r'edited', required: true, includeIfNull: false)
  final bool edited;

  /// Auteur et moins de 15 minutes
  @JsonKey(name: r'can_edit', required: true, includeIfNull: false)
  final bool canEdit;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  /// Racines de la liste seulement : les 2 premières réponses
  @JsonKey(name: r'replies', required: false, includeIfNull: false)
  final List<BlogComment>? replies;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogComment &&
          other.id == id &&
          other.parentId == parentId &&
          other.author == author &&
          other.body == body &&
          other.status == status &&
          other.isMine == isMine &&
          other.liked == liked &&
          other.likesCount == likesCount &&
          other.repliesCount == repliesCount &&
          other.replyToName == replyToName &&
          other.edited == edited &&
          other.canEdit == canEdit &&
          other.createdAt == createdAt &&
          other.replies == replies;

  @override
  int get hashCode =>
      id.hashCode +
      (parentId == null ? 0 : parentId.hashCode) +
      (author == null ? 0 : author.hashCode) +
      body.hashCode +
      status.hashCode +
      isMine.hashCode +
      liked.hashCode +
      likesCount.hashCode +
      repliesCount.hashCode +
      (replyToName == null ? 0 : replyToName.hashCode) +
      edited.hashCode +
      canEdit.hashCode +
      createdAt.hashCode +
      replies.hashCode;

  factory BlogComment.fromJson(Map<String, dynamic> json) =>
      _$BlogCommentFromJson(json);

  Map<String, dynamic> toJson() => _$BlogCommentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// `pending` : visible de son auteur seulement
enum BlogCommentStatusEnum {
  @JsonValue(r'visible')
  visible(r'visible'),
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'deleted')
  deleted(r'deleted');

  const BlogCommentStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

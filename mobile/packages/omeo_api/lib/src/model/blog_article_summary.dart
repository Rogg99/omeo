//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/image.dart';
import 'package:omeo_api/src/model/blog_pillar_ref.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_article_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogArticleSummary {
  /// Returns a new [BlogArticleSummary] instance.
  BlogArticleSummary({
    required this.id,

    required this.slug,

    required this.locale,

    required this.pillar,

    required this.title,

    required this.excerpt,

    required this.cover,

    required this.coverAlt,

    required this.readingMinutes,

    required this.publishedAt,

    required this.updatedAt,

    required this.likesCount,

    required this.commentsCount,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// Adresse dans la langue servie
  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  /// Langue du texte servi
  @JsonKey(name: r'locale', required: true, includeIfNull: false)
  final String locale;

  @JsonKey(name: r'pillar', required: true, includeIfNull: false)
  final BlogPillarRef pillar;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'excerpt', required: true, includeIfNull: false)
  final String excerpt;

  @JsonKey(name: r'cover', required: true, includeIfNull: true)
  final Image? cover;

  @JsonKey(name: r'cover_alt', required: true, includeIfNull: false)
  final String coverAlt;

  // minimum: 1
  @JsonKey(name: r'reading_minutes', required: true, includeIfNull: false)
  final int readingMinutes;

  @JsonKey(name: r'published_at', required: true, includeIfNull: false)
  final DateTime publishedAt;

  @JsonKey(name: r'updated_at', required: true, includeIfNull: false)
  final DateTime updatedAt;

  // minimum: 0
  @JsonKey(name: r'likes_count', required: true, includeIfNull: false)
  final int likesCount;

  /// Commentaires et réponses visibles
  // minimum: 0
  @JsonKey(name: r'comments_count', required: true, includeIfNull: false)
  final int commentsCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogArticleSummary &&
          other.id == id &&
          other.slug == slug &&
          other.locale == locale &&
          other.pillar == pillar &&
          other.title == title &&
          other.excerpt == excerpt &&
          other.cover == cover &&
          other.coverAlt == coverAlt &&
          other.readingMinutes == readingMinutes &&
          other.publishedAt == publishedAt &&
          other.updatedAt == updatedAt &&
          other.likesCount == likesCount &&
          other.commentsCount == commentsCount;

  @override
  int get hashCode =>
      id.hashCode +
      slug.hashCode +
      locale.hashCode +
      pillar.hashCode +
      title.hashCode +
      excerpt.hashCode +
      (cover == null ? 0 : cover.hashCode) +
      coverAlt.hashCode +
      readingMinutes.hashCode +
      publishedAt.hashCode +
      updatedAt.hashCode +
      likesCount.hashCode +
      commentsCount.hashCode;

  factory BlogArticleSummary.fromJson(Map<String, dynamic> json) =>
      _$BlogArticleSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$BlogArticleSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

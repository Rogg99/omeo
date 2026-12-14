//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/admin_blog_article_quotes_inner.dart';
import 'package:omeo_api/src/model/admin_blog_article_faq_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_blog_article.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBlogArticle {
  /// Returns a new [AdminBlogArticle] instance.
  AdminBlogArticle({
    required this.pillarId,

    required this.slug,

    required this.title,

    required this.excerpt,

    required this.body,

    this.keyPoints,

    this.faq,

    this.seoTitle,

    this.seoDescription,

    this.keyword,

    this.coverAlt,

    this.coverUploadId,

    required this.authorName,

    this.reviewedByName,

    this.sourceIds,

    this.quotes,

    this.publishedAt,
  });

  @JsonKey(name: r'pillar_id', required: true, includeIfNull: false)
  final String pillarId;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final Map<String, String> slug;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final Map<String, String> title;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'excerpt', required: true, includeIfNull: false)
  final Map<String, String> excerpt;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final Map<String, String> body;

  @JsonKey(name: r'key_points', required: false, includeIfNull: false)
  final Map<String, List<String>>? keyPoints;

  @JsonKey(name: r'faq', required: false, includeIfNull: false)
  final List<AdminBlogArticleFaqInner>? faq;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'seo_title', required: false, includeIfNull: false)
  final Map<String, String>? seoTitle;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'seo_description', required: false, includeIfNull: false)
  final Map<String, String>? seoDescription;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'keyword', required: false, includeIfNull: false)
  final Map<String, String>? keyword;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'cover_alt', required: false, includeIfNull: false)
  final Map<String, String>? coverAlt;

  @JsonKey(name: r'cover_upload_id', required: false, includeIfNull: false)
  final String? coverUploadId;

  @JsonKey(name: r'author_name', required: true, includeIfNull: false)
  final String authorName;

  @JsonKey(name: r'reviewed_by_name', required: false, includeIfNull: false)
  final String? reviewedByName;

  @JsonKey(name: r'source_ids', required: false, includeIfNull: false)
  final List<String>? sourceIds;

  @JsonKey(name: r'quotes', required: false, includeIfNull: false)
  final List<AdminBlogArticleQuotesInner>? quotes;

  @JsonKey(name: r'published_at', required: false, includeIfNull: false)
  final DateTime? publishedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminBlogArticle &&
          other.pillarId == pillarId &&
          other.slug == slug &&
          other.title == title &&
          other.excerpt == excerpt &&
          other.body == body &&
          other.keyPoints == keyPoints &&
          other.faq == faq &&
          other.seoTitle == seoTitle &&
          other.seoDescription == seoDescription &&
          other.keyword == keyword &&
          other.coverAlt == coverAlt &&
          other.coverUploadId == coverUploadId &&
          other.authorName == authorName &&
          other.reviewedByName == reviewedByName &&
          other.sourceIds == sourceIds &&
          other.quotes == quotes &&
          other.publishedAt == publishedAt;

  @override
  int get hashCode =>
      pillarId.hashCode +
      slug.hashCode +
      title.hashCode +
      excerpt.hashCode +
      body.hashCode +
      keyPoints.hashCode +
      faq.hashCode +
      seoTitle.hashCode +
      seoDescription.hashCode +
      keyword.hashCode +
      coverAlt.hashCode +
      (coverUploadId == null ? 0 : coverUploadId.hashCode) +
      authorName.hashCode +
      reviewedByName.hashCode +
      sourceIds.hashCode +
      quotes.hashCode +
      (publishedAt == null ? 0 : publishedAt.hashCode);

  factory AdminBlogArticle.fromJson(Map<String, dynamic> json) =>
      _$AdminBlogArticleFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBlogArticleToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

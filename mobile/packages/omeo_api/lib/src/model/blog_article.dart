//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/blog_article_all_of_quotes.dart';
import 'package:omeo_api/src/model/blog_article_all_of_faq.dart';
import 'package:omeo_api/src/model/image.dart';
import 'package:omeo_api/src/model/blog_pillar_ref.dart';
import 'package:omeo_api/src/model/blog_article_all_of_cover_credit.dart';
import 'package:omeo_api/src/model/blog_article_all_of_sources.dart';
import 'package:omeo_api/src/model/blog_article_summary.dart';
import 'package:omeo_api/src/model/blog_article_all_of_seo.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_article.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogArticle {
  /// Returns a new [BlogArticle] instance.
  BlogArticle({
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

    required this.locales,

    required this.slugs,

    this.coverCredit,

    required this.body,

    required this.keyPoints,

    required this.faq,

    required this.quotes,

    required this.sources,

    required this.seo,

    required this.authorName,

    required this.reviewedByName,

    required this.related,

    required this.liked,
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

  /// Langues rédigées (les autres sont servies par repli)
  @JsonKey(name: r'locales', required: true, includeIfNull: false)
  final List<String> locales;

  /// Adresse de l'article par langue rédigée (clés = codes de langue)
  @JsonKey(name: r'slugs', required: true, includeIfNull: false)
  final Map<String, String> slugs;

  @JsonKey(name: r'cover_credit', required: false, includeIfNull: false)
  final BlogArticleAllOfCoverCredit? coverCredit;

  /// Markdown, titres à partir de ##
  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final String body;

  @JsonKey(name: r'key_points', required: true, includeIfNull: false)
  final List<String> keyPoints;

  @JsonKey(name: r'faq', required: true, includeIfNull: false)
  final List<BlogArticleAllOfFaq> faq;

  @JsonKey(name: r'quotes', required: true, includeIfNull: false)
  final List<BlogArticleAllOfQuotes> quotes;

  @JsonKey(name: r'sources', required: true, includeIfNull: false)
  final List<BlogArticleAllOfSources> sources;

  @JsonKey(name: r'seo', required: true, includeIfNull: false)
  final BlogArticleAllOfSeo seo;

  @JsonKey(name: r'author_name', required: true, includeIfNull: false)
  final String authorName;

  @JsonKey(name: r'reviewed_by_name', required: true, includeIfNull: true)
  final String? reviewedByName;

  @JsonKey(name: r'related', required: true, includeIfNull: false)
  final List<BlogArticleSummary> related;

  /// Le lecteur connecté aime l'article (false si anonyme)
  @JsonKey(name: r'liked', required: true, includeIfNull: false)
  final bool liked;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogArticle &&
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
          other.commentsCount == commentsCount &&
          other.locales == locales &&
          other.slugs == slugs &&
          other.coverCredit == coverCredit &&
          other.body == body &&
          other.keyPoints == keyPoints &&
          other.faq == faq &&
          other.quotes == quotes &&
          other.sources == sources &&
          other.seo == seo &&
          other.authorName == authorName &&
          other.reviewedByName == reviewedByName &&
          other.related == related &&
          other.liked == liked;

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
      commentsCount.hashCode +
      locales.hashCode +
      slugs.hashCode +
      (coverCredit == null ? 0 : coverCredit.hashCode) +
      body.hashCode +
      keyPoints.hashCode +
      faq.hashCode +
      quotes.hashCode +
      sources.hashCode +
      seo.hashCode +
      authorName.hashCode +
      (reviewedByName == null ? 0 : reviewedByName.hashCode) +
      related.hashCode +
      liked.hashCode;

  factory BlogArticle.fromJson(Map<String, dynamic> json) =>
      _$BlogArticleFromJson(json);

  Map<String, dynamic> toJson() => _$BlogArticleToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

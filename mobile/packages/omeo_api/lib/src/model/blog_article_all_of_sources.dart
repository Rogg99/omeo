//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_article_all_of_sources.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogArticleAllOfSources {
  /// Returns a new [BlogArticleAllOfSources] instance.
  BlogArticleAllOfSources({
    required this.title,

    required this.publisher,

    required this.url,

    required this.doi,

    required this.year,
  });

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'publisher', required: true, includeIfNull: false)
  final String publisher;

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(name: r'doi', required: true, includeIfNull: true)
  final String? doi;

  @JsonKey(name: r'year', required: true, includeIfNull: true)
  final int? year;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogArticleAllOfSources &&
          other.title == title &&
          other.publisher == publisher &&
          other.url == url &&
          other.doi == doi &&
          other.year == year;

  @override
  int get hashCode =>
      title.hashCode +
      publisher.hashCode +
      url.hashCode +
      (doi == null ? 0 : doi.hashCode) +
      (year == null ? 0 : year.hashCode);

  factory BlogArticleAllOfSources.fromJson(Map<String, dynamic> json) =>
      _$BlogArticleAllOfSourcesFromJson(json);

  Map<String, dynamic> toJson() => _$BlogArticleAllOfSourcesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_article_all_of_quotes.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogArticleAllOfQuotes {
  /// Returns a new [BlogArticleAllOfQuotes] instance.
  BlogArticleAllOfQuotes({
    required this.text,

    required this.author,

    required this.sourceUrl,
  });

  @JsonKey(name: r'text', required: true, includeIfNull: false)
  final String text;

  @JsonKey(name: r'author', required: true, includeIfNull: false)
  final String author;

  @JsonKey(name: r'source_url', required: true, includeIfNull: false)
  final String sourceUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogArticleAllOfQuotes &&
          other.text == text &&
          other.author == author &&
          other.sourceUrl == sourceUrl;

  @override
  int get hashCode => text.hashCode + author.hashCode + sourceUrl.hashCode;

  factory BlogArticleAllOfQuotes.fromJson(Map<String, dynamic> json) =>
      _$BlogArticleAllOfQuotesFromJson(json);

  Map<String, dynamic> toJson() => _$BlogArticleAllOfQuotesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

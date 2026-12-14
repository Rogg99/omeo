//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_blog_article_quotes_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBlogArticleQuotesInner {
  /// Returns a new [AdminBlogArticleQuotesInner] instance.
  AdminBlogArticleQuotesInner({
    required this.text,

    required this.author,

    required this.sourceId,
  });

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'text', required: true, includeIfNull: false)
  final Map<String, String> text;

  @JsonKey(name: r'author', required: true, includeIfNull: false)
  final String author;

  @JsonKey(name: r'source_id', required: true, includeIfNull: false)
  final String sourceId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminBlogArticleQuotesInner &&
          other.text == text &&
          other.author == author &&
          other.sourceId == sourceId;

  @override
  int get hashCode => text.hashCode + author.hashCode + sourceId.hashCode;

  factory AdminBlogArticleQuotesInner.fromJson(Map<String, dynamic> json) =>
      _$AdminBlogArticleQuotesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBlogArticleQuotesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

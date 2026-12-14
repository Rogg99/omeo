//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_article_all_of_cover_credit.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogArticleAllOfCoverCredit {
  /// Returns a new [BlogArticleAllOfCoverCredit] instance.
  BlogArticleAllOfCoverCredit({required this.name, required this.url});

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogArticleAllOfCoverCredit &&
          other.name == name &&
          other.url == url;

  @override
  int get hashCode => name.hashCode + url.hashCode;

  factory BlogArticleAllOfCoverCredit.fromJson(Map<String, dynamic> json) =>
      _$BlogArticleAllOfCoverCreditFromJson(json);

  Map<String, dynamic> toJson() => _$BlogArticleAllOfCoverCreditToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

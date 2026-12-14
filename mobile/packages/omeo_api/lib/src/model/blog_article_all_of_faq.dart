//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_article_all_of_faq.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogArticleAllOfFaq {
  /// Returns a new [BlogArticleAllOfFaq] instance.
  BlogArticleAllOfFaq({required this.question, required this.answer});

  @JsonKey(name: r'question', required: true, includeIfNull: false)
  final String question;

  @JsonKey(name: r'answer', required: true, includeIfNull: false)
  final String answer;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogArticleAllOfFaq &&
          other.question == question &&
          other.answer == answer;

  @override
  int get hashCode => question.hashCode + answer.hashCode;

  factory BlogArticleAllOfFaq.fromJson(Map<String, dynamic> json) =>
      _$BlogArticleAllOfFaqFromJson(json);

  Map<String, dynamic> toJson() => _$BlogArticleAllOfFaqToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

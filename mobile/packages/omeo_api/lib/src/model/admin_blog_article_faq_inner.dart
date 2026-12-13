//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_blog_article_faq_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBlogArticleFaqInner {
  /// Returns a new [AdminBlogArticleFaqInner] instance.
  AdminBlogArticleFaqInner({required this.question, required this.answer});

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'question', required: true, includeIfNull: false)
  final Map<String, String> question;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'answer', required: true, includeIfNull: false)
  final Map<String, String> answer;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminBlogArticleFaqInner &&
          other.question == question &&
          other.answer == answer;

  @override
  int get hashCode => question.hashCode + answer.hashCode;

  factory AdminBlogArticleFaqInner.fromJson(Map<String, dynamic> json) =>
      _$AdminBlogArticleFaqInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBlogArticleFaqInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

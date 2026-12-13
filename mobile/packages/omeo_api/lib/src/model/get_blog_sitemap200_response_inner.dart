//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'get_blog_sitemap200_response_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GetBlogSitemap200ResponseInner {
  /// Returns a new [GetBlogSitemap200ResponseInner] instance.
  GetBlogSitemap200ResponseInner({
    required this.pillar,

    required this.slugs,

    required this.updatedAt,
  });

  @JsonKey(name: r'pillar', required: true, includeIfNull: false)
  final String pillar;

  /// Adresse de l'article par langue rédigée (clés = codes de langue)
  @JsonKey(name: r'slugs', required: true, includeIfNull: false)
  final Map<String, String> slugs;

  @JsonKey(name: r'updated_at', required: true, includeIfNull: false)
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GetBlogSitemap200ResponseInner &&
          other.pillar == pillar &&
          other.slugs == slugs &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode => pillar.hashCode + slugs.hashCode + updatedAt.hashCode;

  factory GetBlogSitemap200ResponseInner.fromJson(Map<String, dynamic> json) =>
      _$GetBlogSitemap200ResponseInnerFromJson(json);

  Map<String, dynamic> toJson() => _$GetBlogSitemap200ResponseInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

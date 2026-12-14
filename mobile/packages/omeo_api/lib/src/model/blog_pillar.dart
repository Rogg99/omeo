//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_pillar.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogPillar {
  /// Returns a new [BlogPillar] instance.
  BlogPillar({
    required this.slug,

    required this.name,

    required this.color,

    required this.description,

    required this.articlesCount,
  });

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'color', required: true, includeIfNull: false)
  final String color;

  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final String description;

  // minimum: 0
  @JsonKey(name: r'articles_count', required: true, includeIfNull: false)
  final int articlesCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogPillar &&
          other.slug == slug &&
          other.name == name &&
          other.color == color &&
          other.description == description &&
          other.articlesCount == articlesCount;

  @override
  int get hashCode =>
      slug.hashCode +
      name.hashCode +
      color.hashCode +
      description.hashCode +
      articlesCount.hashCode;

  factory BlogPillar.fromJson(Map<String, dynamic> json) =>
      _$BlogPillarFromJson(json);

  Map<String, dynamic> toJson() => _$BlogPillarToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

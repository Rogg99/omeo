//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_blog_pillar.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBlogPillar {
  /// Returns a new [AdminBlogPillar] instance.
  AdminBlogPillar({
    required this.slug,

    required this.name,

    required this.description,

    required this.color,

    this.order,
  });

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final Map<String, String> name;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final Map<String, String> description;

  @JsonKey(name: r'color', required: true, includeIfNull: false)
  final String color;

  // minimum: 0
  @JsonKey(name: r'order', required: false, includeIfNull: false)
  final int? order;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminBlogPillar &&
          other.slug == slug &&
          other.name == name &&
          other.description == description &&
          other.color == color &&
          other.order == order;

  @override
  int get hashCode =>
      slug.hashCode +
      name.hashCode +
      description.hashCode +
      color.hashCode +
      order.hashCode;

  factory AdminBlogPillar.fromJson(Map<String, dynamic> json) =>
      _$AdminBlogPillarFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBlogPillarToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

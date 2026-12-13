//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_pillar_ref.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogPillarRef {
  /// Returns a new [BlogPillarRef] instance.
  BlogPillarRef({required this.slug, required this.name, required this.color});

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'color', required: true, includeIfNull: false)
  final String color;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogPillarRef &&
          other.slug == slug &&
          other.name == name &&
          other.color == color;

  @override
  int get hashCode => slug.hashCode + name.hashCode + color.hashCode;

  factory BlogPillarRef.fromJson(Map<String, dynamic> json) =>
      _$BlogPillarRefFromJson(json);

  Map<String, dynamic> toJson() => _$BlogPillarRefToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

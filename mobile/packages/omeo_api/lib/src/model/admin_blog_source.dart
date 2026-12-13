//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_blog_source.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBlogSource {
  /// Returns a new [AdminBlogSource] instance.
  AdminBlogSource({
    required this.title,

    required this.publisher,

    required this.url,

    this.doi,

    this.year,
  });

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'publisher', required: true, includeIfNull: false)
  final String publisher;

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(name: r'doi', required: false, includeIfNull: false)
  final String? doi;

  @JsonKey(name: r'year', required: false, includeIfNull: false)
  final int? year;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminBlogSource &&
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
      doi.hashCode +
      (year == null ? 0 : year.hashCode);

  factory AdminBlogSource.fromJson(Map<String, dynamic> json) =>
      _$AdminBlogSourceFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBlogSourceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

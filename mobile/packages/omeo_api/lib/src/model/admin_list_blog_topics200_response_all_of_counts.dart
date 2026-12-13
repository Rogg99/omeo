//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_list_blog_topics200_response_all_of_counts.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminListBlogTopics200ResponseAllOfCounts {
  /// Returns a new [AdminListBlogTopics200ResponseAllOfCounts] instance.
  AdminListBlogTopics200ResponseAllOfCounts({
    required this.ideas,

    required this.refresh,

    required this.rejected,
  });

  @JsonKey(name: r'ideas', required: true, includeIfNull: false)
  final int ideas;

  @JsonKey(name: r'refresh', required: true, includeIfNull: false)
  final int refresh;

  @JsonKey(name: r'rejected', required: true, includeIfNull: false)
  final int rejected;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminListBlogTopics200ResponseAllOfCounts &&
          other.ideas == ideas &&
          other.refresh == refresh &&
          other.rejected == rejected;

  @override
  int get hashCode => ideas.hashCode + refresh.hashCode + rejected.hashCode;

  factory AdminListBlogTopics200ResponseAllOfCounts.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminListBlogTopics200ResponseAllOfCountsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminListBlogTopics200ResponseAllOfCountsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_list_blog_comments200_response_all_of_counts.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminListBlogComments200ResponseAllOfCounts {
  /// Returns a new [AdminListBlogComments200ResponseAllOfCounts] instance.
  AdminListBlogComments200ResponseAllOfCounts({
    required this.pending,

    required this.reported,

    required this.hidden,
  });

  @JsonKey(name: r'pending', required: true, includeIfNull: false)
  final int pending;

  @JsonKey(name: r'reported', required: true, includeIfNull: false)
  final int reported;

  @JsonKey(name: r'hidden', required: true, includeIfNull: false)
  final int hidden;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminListBlogComments200ResponseAllOfCounts &&
          other.pending == pending &&
          other.reported == reported &&
          other.hidden == hidden;

  @override
  int get hashCode => pending.hashCode + reported.hashCode + hidden.hashCode;

  factory AdminListBlogComments200ResponseAllOfCounts.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminListBlogComments200ResponseAllOfCountsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminListBlogComments200ResponseAllOfCountsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

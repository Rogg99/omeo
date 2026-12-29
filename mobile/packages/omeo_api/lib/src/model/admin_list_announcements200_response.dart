//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/marketing_announcement.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_list_announcements200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminListAnnouncements200Response {
  /// Returns a new [AdminListAnnouncements200Response] instance.
  AdminListAnnouncements200Response({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<MarketingAnnouncement> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminListAnnouncements200Response && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory AdminListAnnouncements200Response.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminListAnnouncements200ResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminListAnnouncements200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

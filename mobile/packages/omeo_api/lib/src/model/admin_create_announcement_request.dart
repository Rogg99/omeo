//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_create_announcement_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminCreateAnnouncementRequest {
  /// Returns a new [AdminCreateAnnouncementRequest] instance.
  AdminCreateAnnouncementRequest({
    required this.version,

    required this.notes,

    this.countries,
  });

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final String version;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'notes', required: true, includeIfNull: false)
  final Map<String, String> notes;

  @JsonKey(name: r'countries', required: false, includeIfNull: false)
  final List<String>? countries;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminCreateAnnouncementRequest &&
          other.version == version &&
          other.notes == notes &&
          other.countries == countries;

  @override
  int get hashCode => version.hashCode + notes.hashCode + countries.hashCode;

  factory AdminCreateAnnouncementRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminCreateAnnouncementRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdminCreateAnnouncementRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_announcement.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingAnnouncement {
  /// Returns a new [MarketingAnnouncement] instance.
  MarketingAnnouncement({
    required this.id,

    required this.version,

    required this.notes,

    required this.countries,

    required this.status,

    required this.sentAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final String version;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'notes', required: true, includeIfNull: false)
  final Map<String, String> notes;

  @JsonKey(name: r'countries', required: true, includeIfNull: false)
  final List<String> countries;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final MarketingAnnouncementStatusEnum status;

  @JsonKey(name: r'sent_at', required: true, includeIfNull: true)
  final DateTime? sentAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingAnnouncement &&
          other.id == id &&
          other.version == version &&
          other.notes == notes &&
          other.countries == countries &&
          other.status == status &&
          other.sentAt == sentAt;

  @override
  int get hashCode =>
      id.hashCode +
      version.hashCode +
      notes.hashCode +
      countries.hashCode +
      status.hashCode +
      (sentAt == null ? 0 : sentAt.hashCode);

  factory MarketingAnnouncement.fromJson(Map<String, dynamic> json) =>
      _$MarketingAnnouncementFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingAnnouncementToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MarketingAnnouncementStatusEnum {
  @JsonValue(r'draft')
  draft(r'draft'),
  @JsonValue(r'approved')
  approved(r'approved'),
  @JsonValue(r'sent')
  sent(r'sent');

  const MarketingAnnouncementStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_annotator_detail_all_of_events.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnnotatorDetailAllOfEvents {
  /// Returns a new [AdminAnnotatorDetailAllOfEvents] instance.
  AdminAnnotatorDetailAllOfEvents({
    required this.action,

    required this.after,

    required this.reason,

    required this.createdAt,
  });

  @JsonKey(name: r'action', required: true, includeIfNull: false)
  final String action;

  @JsonKey(name: r'after', required: true, includeIfNull: false)
  final Map<String, Object> after;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnnotatorDetailAllOfEvents &&
          other.action == action &&
          other.after == after &&
          other.reason == reason &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      action.hashCode + after.hashCode + reason.hashCode + createdAt.hashCode;

  factory AdminAnnotatorDetailAllOfEvents.fromJson(Map<String, dynamic> json) =>
      _$AdminAnnotatorDetailAllOfEventsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminAnnotatorDetailAllOfEventsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

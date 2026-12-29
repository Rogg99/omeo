//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_warning.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_warnings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorWarnings {
  /// Returns a new [AnnotatorWarnings] instance.
  AnnotatorWarnings({required this.warnings, required this.unreadCount});

  @JsonKey(name: r'warnings', required: true, includeIfNull: false)
  final List<AnnotatorWarning> warnings;

  // minimum: 0
  @JsonKey(name: r'unread_count', required: true, includeIfNull: false)
  final int unreadCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorWarnings &&
          other.warnings == warnings &&
          other.unreadCount == unreadCount;

  @override
  int get hashCode => warnings.hashCode + unreadCount.hashCode;

  factory AnnotatorWarnings.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorWarningsFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorWarningsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

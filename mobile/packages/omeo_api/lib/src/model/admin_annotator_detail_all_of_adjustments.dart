//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_annotator_detail_all_of_adjustments.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnnotatorDetailAllOfAdjustments {
  /// Returns a new [AdminAnnotatorDetailAllOfAdjustments] instance.
  AdminAnnotatorDetailAllOfAdjustments({
    required this.cents,

    required this.reason,

    required this.applied,

    required this.createdAt,
  });

  @JsonKey(name: r'cents', required: true, includeIfNull: false)
  final int cents;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @JsonKey(name: r'applied', required: true, includeIfNull: false)
  final bool applied;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnnotatorDetailAllOfAdjustments &&
          other.cents == cents &&
          other.reason == reason &&
          other.applied == applied &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      cents.hashCode + reason.hashCode + applied.hashCode + createdAt.hashCode;

  factory AdminAnnotatorDetailAllOfAdjustments.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminAnnotatorDetailAllOfAdjustmentsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminAnnotatorDetailAllOfAdjustmentsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

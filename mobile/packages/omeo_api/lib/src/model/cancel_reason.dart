//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum CancelReason {
  @JsonValue(r'too_expensive')
  tooExpensive(r'too_expensive'),
  @JsonValue(r'not_used')
  notUsed(r'not_used'),
  @JsonValue(r'scan_wrong')
  scanWrong(r'scan_wrong'),
  @JsonValue(r'goal_reached')
  goalReached(r'goal_reached'),
  @JsonValue(r'other')
  other(r'other');

  const CancelReason(this.value);

  final String value;

  @override
  String toString() => value;
}

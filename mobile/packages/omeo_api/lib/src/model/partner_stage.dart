//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum PartnerStage {
  @JsonValue(r'spotted')
  spotted(r'spotted'),
  @JsonValue(r'contacted')
  contacted(r'contacted'),
  @JsonValue(r'replied')
  replied(r'replied'),
  @JsonValue(r'meeting')
  meeting(r'meeting'),
  @JsonValue(r'agreed')
  agreed(r'agreed'),
  @JsonValue(r'declined')
  declined(r'declined'),
  @JsonValue(r'unsubscribed')
  unsubscribed(r'unsubscribed');

  const PartnerStage(this.value);

  final String value;

  @override
  String toString() => value;
}

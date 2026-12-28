//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum BetaStatus {
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'confirmed')
  confirmed(r'confirmed'),
  @JsonValue(r'approved')
  approved(r'approved'),
  @JsonValue(r'rejected')
  rejected(r'rejected'),
  @JsonValue(r'unsubscribed')
  unsubscribed(r'unsubscribed');

  const BetaStatus(this.value);

  final String value;

  @override
  String toString() => value;
}

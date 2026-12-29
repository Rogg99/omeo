//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum MarketingAssetStatus {
  @JsonValue(r'draft')
  draft(r'draft'),
  @JsonValue(r'rejected')
  rejected(r'rejected'),
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'approved')
  approved(r'approved'),
  @JsonValue(r'archived')
  archived(r'archived');

  const MarketingAssetStatus(this.value);

  final String value;

  @override
  String toString() => value;
}

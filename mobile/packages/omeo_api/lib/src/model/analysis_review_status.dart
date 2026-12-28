//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Vérification humaine par les annotateurs (F13). Absente tant que l analyse n est pas proposée.
enum AnalysisReviewStatus {
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'verified')
  verified(r'verified'),
  @JsonValue(r'unusable')
  unusable(r'unusable');

  const AnalysisReviewStatus(this.value);

  final String value;

  @override
  String toString() => value;
}

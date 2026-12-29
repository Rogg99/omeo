//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum MarketingLevel {
  @JsonValue(r'simple')
  simple(r'simple'),
  @JsonValue(r'warning')
  warning(r'warning'),
  @JsonValue(r'medium')
  medium(r'medium'),
  @JsonValue(r'critical')
  critical(r'critical');

  const MarketingLevel(this.value);

  final String value;

  @override
  String toString() => value;
}

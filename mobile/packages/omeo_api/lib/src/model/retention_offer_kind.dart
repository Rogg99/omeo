//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum RetentionOfferKind {
  @JsonValue(r'discount')
  discount(r'discount'),
  @JsonValue(r'pause')
  pause(r'pause'),
  @JsonValue(r'free_days')
  freeDays(r'free_days'),
  @JsonValue(r'program')
  program(r'program'),
  @JsonValue(r'none')
  none(r'none');

  const RetentionOfferKind(this.value);

  final String value;

  @override
  String toString() => value;
}

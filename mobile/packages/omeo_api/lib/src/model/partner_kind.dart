//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum PartnerKind {
  @JsonValue(r'gym')
  gym(r'gym'),
  @JsonValue(r'nutritionist')
  nutritionist(r'nutritionist'),
  @JsonValue(r'clinic')
  clinic(r'clinic'),
  @JsonValue(r'pharmacy')
  pharmacy(r'pharmacy'),
  @JsonValue(r'company')
  company(r'company'),
  @JsonValue(r'insurer')
  insurer(r'insurer'),
  @JsonValue(r'school')
  school(r'school'),
  @JsonValue(r'restaurant')
  restaurant(r'restaurant'),
  @JsonValue(r'creator')
  creator(r'creator'),
  @JsonValue(r'ngo')
  ngo(r'ngo'),
  @JsonValue(r'event')
  event(r'event');

  const PartnerKind(this.value);

  final String value;

  @override
  String toString() => value;
}

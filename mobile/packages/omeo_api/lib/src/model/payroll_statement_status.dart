//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum PayrollStatementStatus {
  @JsonValue(r'to_pay')
  toPay(r'to_pay'),
  @JsonValue(r'below_minimum')
  belowMinimum(r'below_minimum'),
  @JsonValue(r'frozen')
  frozen(r'frozen'),
  @JsonValue(r'empty')
  empty(r'empty'),
  @JsonValue(r'paid')
  paid(r'paid');

  const PayrollStatementStatus(this.value);

  final String value;

  @override
  String toString() => value;
}

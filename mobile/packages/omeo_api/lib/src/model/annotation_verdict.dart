//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum AnnotationVerdict {
  @JsonValue(r'confirm')
  confirm(r'confirm'),
  @JsonValue(r'wrong_dish')
  wrongDish(r'wrong_dish'),
  @JsonValue(r'unusable')
  unusable(r'unusable'),
  @JsonValue(r'skip')
  skip(r'skip');

  const AnnotationVerdict(this.value);

  final String value;

  @override
  String toString() => value;
}

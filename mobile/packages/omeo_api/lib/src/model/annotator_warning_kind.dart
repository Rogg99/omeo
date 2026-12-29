//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum AnnotatorWarningKind {
  @JsonValue(r'tier_watch')
  tierWatch(r'tier_watch'),
  @JsonValue(r'too_fast')
  tooFast(r'too_fast'),
  @JsonValue(r'same_answers')
  sameAnswers(r'same_answers'),
  @JsonValue(r'retrain')
  retrain(r'retrain'),
  @JsonValue(r'suspended')
  suspended(r'suspended'),
  @JsonValue(r'tier_up')
  tierUp(r'tier_up');

  const AnnotatorWarningKind(this.value);

  final String value;

  @override
  String toString() => value;
}

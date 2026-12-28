//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// calibrating (avis à moitié), good 🟢, watch 🟡, retrain 🟠 (avis exclus, cartes guidées), suspended 🔴
enum AnnotatorTier {
  @JsonValue(r'calibrating')
  calibrating(r'calibrating'),
  @JsonValue(r'good')
  good(r'good'),
  @JsonValue(r'watch')
  watch(r'watch'),
  @JsonValue(r'retrain')
  retrain(r'retrain'),
  @JsonValue(r'suspended')
  suspended(r'suspended');

  const AnnotatorTier(this.value);

  final String value;

  @override
  String toString() => value;
}

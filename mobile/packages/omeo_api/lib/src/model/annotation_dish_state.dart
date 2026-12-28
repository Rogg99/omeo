//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// consensus : toutes les analyses tranchées ; disputed : au moins une à arbitrer ; in_progress sinon
enum AnnotationDishState {
  @JsonValue(r'consensus')
  consensus(r'consensus'),
  @JsonValue(r'in_progress')
  inProgress(r'in_progress'),
  @JsonValue(r'disputed')
  disputed(r'disputed');

  const AnnotationDishState(this.value);

  final String value;

  @override
  String toString() => value;
}

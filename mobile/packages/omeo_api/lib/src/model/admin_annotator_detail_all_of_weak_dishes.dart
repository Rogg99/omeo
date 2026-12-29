//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_annotator_detail_all_of_weak_dishes.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnnotatorDetailAllOfWeakDishes {
  /// Returns a new [AdminAnnotatorDetailAllOfWeakDishes] instance.
  AdminAnnotatorDetailAllOfWeakDishes({
    required this.label,

    required this.mistakes,
  });

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'mistakes', required: true, includeIfNull: false)
  final int mistakes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnnotatorDetailAllOfWeakDishes &&
          other.label == label &&
          other.mistakes == mistakes;

  @override
  int get hashCode => label.hashCode + mistakes.hashCode;

  factory AdminAnnotatorDetailAllOfWeakDishes.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminAnnotatorDetailAllOfWeakDishesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminAnnotatorDetailAllOfWeakDishesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'verified_dish.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VerifiedDish {
  /// Returns a new [VerifiedDish] instance.
  VerifiedDish({required this.key, required this.label});

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerifiedDish && other.key == key && other.label == label;

  @override
  int get hashCode => key.hashCode + label.hashCode;

  factory VerifiedDish.fromJson(Map<String, dynamic> json) =>
      _$VerifiedDishFromJson(json);

  Map<String, dynamic> toJson() => _$VerifiedDishToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

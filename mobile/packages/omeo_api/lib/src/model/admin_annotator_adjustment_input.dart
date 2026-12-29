//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_annotator_adjustment_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnnotatorAdjustmentInput {
  /// Returns a new [AdminAnnotatorAdjustmentInput] instance.
  AdminAnnotatorAdjustmentInput({required this.cents, required this.reason});

  /// Non nul ; négatif pour un retrait, au plus le plafond hebdomadaire
  @JsonKey(name: r'cents', required: true, includeIfNull: false)
  final int cents;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnnotatorAdjustmentInput &&
          other.cents == cents &&
          other.reason == reason;

  @override
  int get hashCode => cents.hashCode + reason.hashCode;

  factory AdminAnnotatorAdjustmentInput.fromJson(Map<String, dynamic> json) =>
      _$AdminAnnotatorAdjustmentInputFromJson(json);

  Map<String, dynamic> toJson() => _$AdminAnnotatorAdjustmentInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

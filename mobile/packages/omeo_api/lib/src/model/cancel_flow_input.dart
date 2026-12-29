//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/cancel_reason.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cancel_flow_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CancelFlowInput {
  /// Returns a new [CancelFlowInput] instance.
  CancelFlowInput({required this.reason});

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final CancelReason reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CancelFlowInput && other.reason == reason;

  @override
  int get hashCode => reason.hashCode;

  factory CancelFlowInput.fromJson(Map<String, dynamic> json) =>
      _$CancelFlowInputFromJson(json);

  Map<String, dynamic> toJson() => _$CancelFlowInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

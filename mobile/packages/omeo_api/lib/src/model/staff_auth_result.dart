//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/tokens.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'staff_auth_result.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StaffAuthResult {
  /// Returns a new [StaffAuthResult] instance.
  StaffAuthResult({required this.tokens});

  @JsonKey(name: r'tokens', required: true, includeIfNull: false)
  final Tokens tokens;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StaffAuthResult && other.tokens == tokens;

  @override
  int get hashCode => tokens.hashCode;

  factory StaffAuthResult.fromJson(Map<String, dynamic> json) =>
      _$StaffAuthResultFromJson(json);

  Map<String, dynamic> toJson() => _$StaffAuthResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

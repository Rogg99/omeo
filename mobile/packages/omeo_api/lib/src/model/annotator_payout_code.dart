//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_payout_code.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorPayoutCode {
  /// Returns a new [AnnotatorPayoutCode] instance.
  AnnotatorPayoutCode({required this.code});

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorPayoutCode && other.code == code;

  @override
  int get hashCode => code.hashCode;

  factory AnnotatorPayoutCode.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorPayoutCodeFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorPayoutCodeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

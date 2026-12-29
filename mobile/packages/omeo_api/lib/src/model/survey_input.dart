//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'survey_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SurveyInput {
  /// Returns a new [SurveyInput] instance.
  SurveyInput({required this.score, this.comment});

  // minimum: 0
  // maximum: 10
  @JsonKey(name: r'score', required: true, includeIfNull: false)
  final int score;

  @JsonKey(name: r'comment', required: false, includeIfNull: false)
  final String? comment;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SurveyInput && other.score == score && other.comment == comment;

  @override
  int get hashCode => score.hashCode + comment.hashCode;

  factory SurveyInput.fromJson(Map<String, dynamic> json) =>
      _$SurveyInputFromJson(json);

  Map<String, dynamic> toJson() => _$SurveyInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

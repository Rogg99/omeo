//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'get_survey200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GetSurvey200Response {
  /// Returns a new [GetSurvey200Response] instance.
  GetSurvey200Response({required this.due});

  @JsonKey(name: r'due', required: true, includeIfNull: false)
  final bool due;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GetSurvey200Response && other.due == due;

  @override
  int get hashCode => due.hashCode;

  factory GetSurvey200Response.fromJson(Map<String, dynamic> json) =>
      _$GetSurvey200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GetSurvey200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

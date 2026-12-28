//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Annotator {
  /// Returns a new [Annotator] instance.
  Annotator({required this.country, required this.status, required this.since});

  /// ISO 3166-1 alpha-2
  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AnnotatorStatusEnum status;

  @JsonKey(name: r'since', required: true, includeIfNull: false)
  final DateTime since;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Annotator &&
          other.country == country &&
          other.status == status &&
          other.since == since;

  @override
  int get hashCode => country.hashCode + status.hashCode + since.hashCode;

  factory Annotator.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AnnotatorStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'suspended')
  suspended(r'suspended');

  const AnnotatorStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

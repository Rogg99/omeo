//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_reliability.dart';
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
  Annotator({
    required this.country,

    required this.status,

    required this.since,

    required this.isValidator,

    required this.reliability,
  });

  /// ISO 3166-1 alpha-2
  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AnnotatorStatusEnum status;

  @JsonKey(name: r'since', required: true, includeIfNull: false)
  final DateTime since;

  /// Peut trancher les analyses en désaccord (F8)
  @JsonKey(name: r'is_validator', required: true, includeIfNull: false)
  final bool isValidator;

  @JsonKey(name: r'reliability', required: true, includeIfNull: false)
  final AnnotatorReliability reliability;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Annotator &&
          other.country == country &&
          other.status == status &&
          other.since == since &&
          other.isValidator == isValidator &&
          other.reliability == reliability;

  @override
  int get hashCode =>
      country.hashCode +
      status.hashCode +
      since.hashCode +
      isValidator.hashCode +
      reliability.hashCode;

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

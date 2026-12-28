//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'integration_required.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IntegrationRequired {
  /// Returns a new [IntegrationRequired] instance.
  IntegrationRequired({this.config, this.secrets});

  @JsonKey(name: r'config', required: false, includeIfNull: false)
  final List<String>? config;

  @JsonKey(name: r'secrets', required: false, includeIfNull: false)
  final List<String>? secrets;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IntegrationRequired &&
          other.config == config &&
          other.secrets == secrets;

  @override
  int get hashCode => config.hashCode + secrets.hashCode;

  factory IntegrationRequired.fromJson(Map<String, dynamic> json) =>
      _$IntegrationRequiredFromJson(json);

  Map<String, dynamic> toJson() => _$IntegrationRequiredToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

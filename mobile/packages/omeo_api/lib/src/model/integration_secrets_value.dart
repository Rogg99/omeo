//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'integration_secrets_value.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IntegrationSecretsValue {
  /// Returns a new [IntegrationSecretsValue] instance.
  IntegrationSecretsValue({required this.set_, this.last4});

  @JsonKey(name: r'set', required: true, includeIfNull: false)
  final bool set_;

  @JsonKey(name: r'last4', required: false, includeIfNull: false)
  final String? last4;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IntegrationSecretsValue &&
          other.set_ == set_ &&
          other.last4 == last4;

  @override
  int get hashCode => set_.hashCode + (last4 == null ? 0 : last4.hashCode);

  factory IntegrationSecretsValue.fromJson(Map<String, dynamic> json) =>
      _$IntegrationSecretsValueFromJson(json);

  Map<String, dynamic> toJson() => _$IntegrationSecretsValueToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

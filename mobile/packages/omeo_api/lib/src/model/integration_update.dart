//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'integration_update.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IntegrationUpdate {
  /// Returns a new [IntegrationUpdate] instance.
  IntegrationUpdate({
    this.enabled,

    this.priority,

    this.config,

    this.secrets,

    required this.reason,
  });

  @JsonKey(name: r'enabled', required: false, includeIfNull: false)
  final bool? enabled;

  // minimum: 1
  // maximum: 1000
  @JsonKey(name: r'priority', required: false, includeIfNull: false)
  final int? priority;

  @JsonKey(name: r'config', required: false, includeIfNull: false)
  final Map<String, String?>? config;

  /// Clé absente = inchangée ; vide ou null = supprimée (secret_key, webhook_secret, api_key)
  @JsonKey(name: r'secrets', required: false, includeIfNull: false)
  final Map<String, String?>? secrets;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IntegrationUpdate &&
          other.enabled == enabled &&
          other.priority == priority &&
          other.config == config &&
          other.secrets == secrets &&
          other.reason == reason;

  @override
  int get hashCode =>
      enabled.hashCode +
      priority.hashCode +
      config.hashCode +
      secrets.hashCode +
      reason.hashCode;

  factory IntegrationUpdate.fromJson(Map<String, dynamic> json) =>
      _$IntegrationUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$IntegrationUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

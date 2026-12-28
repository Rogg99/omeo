//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/integration_required.dart';
import 'package:omeo_api/src/model/integration_secrets_value.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'integration.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Integration {
  /// Returns a new [Integration] instance.
  Integration({
    required this.kind,

    required this.code,

    required this.label,

    required this.enabled,

    required this.priority,

    required this.configured,

    required this.config,

    required this.secrets,

    required this.required_,

    this.updatedAt,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final IntegrationKindEnum kind;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final IntegrationCodeEnum code;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  /// Le plus petit est essayé en premier (IA)
  @JsonKey(name: r'priority', required: true, includeIfNull: false)
  final int priority;

  /// Toutes les valeurs obligatoires sont renseignées
  @JsonKey(name: r'configured', required: true, includeIfNull: false)
  final bool configured;

  /// base_url, vision_model, text_model, translation_model (IA)
  @JsonKey(name: r'config', required: true, includeIfNull: false)
  final Map<String, String?> config;

  /// Jamais renvoyés en clair
  @JsonKey(name: r'secrets', required: true, includeIfNull: false)
  final Map<String, IntegrationSecretsValue> secrets;

  @JsonKey(name: r'required', required: true, includeIfNull: false)
  final IntegrationRequired required_;

  @JsonKey(name: r'updated_at', required: false, includeIfNull: false)
  final DateTime? updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Integration &&
          other.kind == kind &&
          other.code == code &&
          other.label == label &&
          other.enabled == enabled &&
          other.priority == priority &&
          other.configured == configured &&
          other.config == config &&
          other.secrets == secrets &&
          other.required_ == required_ &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      kind.hashCode +
      code.hashCode +
      label.hashCode +
      enabled.hashCode +
      priority.hashCode +
      configured.hashCode +
      config.hashCode +
      secrets.hashCode +
      required_.hashCode +
      (updatedAt == null ? 0 : updatedAt.hashCode);

  factory Integration.fromJson(Map<String, dynamic> json) =>
      _$IntegrationFromJson(json);

  Map<String, dynamic> toJson() => _$IntegrationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum IntegrationKindEnum {
  @JsonValue(r'payment')
  payment(r'payment'),
  @JsonValue(r'ai')
  ai(r'ai');

  const IntegrationKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum IntegrationCodeEnum {
  @JsonValue(r'chariow')
  chariow(r'chariow'),
  @JsonValue(r'stripe')
  stripe(r'stripe'),
  @JsonValue(r'openrouter')
  openrouter(r'openrouter'),
  @JsonValue(r'rodiumai')
  rodiumai(r'rodiumai');

  const IntegrationCodeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'settings_ai.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SettingsAi {
  /// Returns a new [SettingsAi] instance.
  SettingsAi({
    this.visionModel,

    this.textModel,

    this.translationModel,

    this.foodscanModel,

    this.openrouterApiKey,

    this.openrouterApiKeySet,

    this.openrouterApiKeyHint,

    this.unsplashAccessKey,

    this.unsplashAccessKeySet,

    this.unsplashAccessKeyHint,

    this.promptVersion,

    this.systemPrompt,

    this.lowConfidenceThreshold,

    this.monthlyBudgetUsd,
  });

  @JsonKey(name: r'vision_model', required: false, includeIfNull: false)
  final String? visionModel;

  @JsonKey(name: r'text_model', required: false, includeIfNull: false)
  final String? textModel;

  @JsonKey(name: r'translation_model', required: false, includeIfNull: false)
  final String? translationModel;

  /// Modèle du scan des repas ; vide : vision_model
  @JsonKey(name: r'foodscan_model', required: false, includeIfNull: false)
  final String? foodscanModel;

  /// Clé OpenRouter, stockée chiffrée et jamais renvoyée. Absente ou vide : inchangée ; null : effacée
  @JsonKey(name: r'openrouter_api_key', required: false, includeIfNull: false)
  final String? openrouterApiKey;

  /// Une clé OpenRouter est enregistrée
  @JsonKey(
    name: r'openrouter_api_key_set',
    required: false,
    includeIfNull: false,
  )
  final bool? openrouterApiKeySet;

  /// 4 derniers caractères de la clé, précédés de …
  @JsonKey(
    name: r'openrouter_api_key_hint',
    required: false,
    includeIfNull: false,
  )
  final String? openrouterApiKeyHint;

  /// Clé d'accès Unsplash (couvertures des brouillons du blog), stockée chiffrée et jamais renvoyée. Absente ou vide : inchangée ; null : effacée
  @JsonKey(name: r'unsplash_access_key', required: false, includeIfNull: false)
  final String? unsplashAccessKey;

  /// Une clé Unsplash est enregistrée
  @JsonKey(
    name: r'unsplash_access_key_set',
    required: false,
    includeIfNull: false,
  )
  final bool? unsplashAccessKeySet;

  /// 4 derniers caractères de la clé, précédés de …
  @JsonKey(
    name: r'unsplash_access_key_hint',
    required: false,
    includeIfNull: false,
  )
  final String? unsplashAccessKeyHint;

  @JsonKey(name: r'prompt_version', required: false, includeIfNull: false)
  final String? promptVersion;

  @JsonKey(name: r'system_prompt', required: false, includeIfNull: false)
  final String? systemPrompt;

  @JsonKey(
    name: r'low_confidence_threshold',
    required: false,
    includeIfNull: false,
  )
  final num? lowConfidenceThreshold;

  @JsonKey(name: r'monthly_budget_usd', required: false, includeIfNull: false)
  final num? monthlyBudgetUsd;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsAi &&
          other.visionModel == visionModel &&
          other.textModel == textModel &&
          other.translationModel == translationModel &&
          other.foodscanModel == foodscanModel &&
          other.openrouterApiKey == openrouterApiKey &&
          other.openrouterApiKeySet == openrouterApiKeySet &&
          other.openrouterApiKeyHint == openrouterApiKeyHint &&
          other.unsplashAccessKey == unsplashAccessKey &&
          other.unsplashAccessKeySet == unsplashAccessKeySet &&
          other.unsplashAccessKeyHint == unsplashAccessKeyHint &&
          other.promptVersion == promptVersion &&
          other.systemPrompt == systemPrompt &&
          other.lowConfidenceThreshold == lowConfidenceThreshold &&
          other.monthlyBudgetUsd == monthlyBudgetUsd;

  @override
  int get hashCode =>
      visionModel.hashCode +
      textModel.hashCode +
      translationModel.hashCode +
      foodscanModel.hashCode +
      (openrouterApiKey == null ? 0 : openrouterApiKey.hashCode) +
      openrouterApiKeySet.hashCode +
      (openrouterApiKeyHint == null ? 0 : openrouterApiKeyHint.hashCode) +
      (unsplashAccessKey == null ? 0 : unsplashAccessKey.hashCode) +
      unsplashAccessKeySet.hashCode +
      (unsplashAccessKeyHint == null ? 0 : unsplashAccessKeyHint.hashCode) +
      promptVersion.hashCode +
      systemPrompt.hashCode +
      lowConfidenceThreshold.hashCode +
      monthlyBudgetUsd.hashCode;

  factory SettingsAi.fromJson(Map<String, dynamic> json) =>
      _$SettingsAiFromJson(json);

  Map<String, dynamic> toJson() => _$SettingsAiToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

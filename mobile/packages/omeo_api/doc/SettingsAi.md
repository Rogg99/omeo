# omeo_api.model.SettingsAi

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**visionModel** | **String** |  | [optional] 
**textModel** | **String** |  | [optional] 
**translationModel** | **String** |  | [optional] 
**foodscanModel** | **String** | Modèle du scan des repas ; vide : vision_model | [optional] 
**openrouterApiKey** | **String** | Clé OpenRouter, stockée chiffrée et jamais renvoyée. Absente ou vide : inchangée ; null : effacée | [optional] 
**openrouterApiKeySet** | **bool** | Une clé OpenRouter est enregistrée | [optional] 
**openrouterApiKeyHint** | **String** | 4 derniers caractères de la clé, précédés de … | [optional] 
**unsplashAccessKey** | **String** | Clé d'accès Unsplash (couvertures des brouillons du blog), stockée chiffrée et jamais renvoyée. Absente ou vide : inchangée ; null : effacée | [optional] 
**unsplashAccessKeySet** | **bool** | Une clé Unsplash est enregistrée | [optional] 
**unsplashAccessKeyHint** | **String** | 4 derniers caractères de la clé, précédés de … | [optional] 
**promptVersion** | **String** |  | [optional] 
**systemPrompt** | **String** |  | [optional] 
**lowConfidenceThreshold** | **num** |  | [optional] 
**monthlyBudgetUsd** | **num** |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



# omeo_api.model.Integration

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**kind** | **String** |  | 
**code** | **String** |  | 
**label** | **String** |  | 
**enabled** | **bool** |  | 
**priority** | **int** | Le plus petit est essayé en premier (IA) | 
**configured** | **bool** | Toutes les valeurs obligatoires sont renseignées | 
**config** | **Map&lt;String, String?&gt;** | base_url, vision_model, text_model, translation_model (IA) | 
**secrets** | [**Map&lt;String, IntegrationSecretsValue&gt;**](IntegrationSecretsValue.md) | Jamais renvoyés en clair | 
**required_** | [**IntegrationRequired**](IntegrationRequired.md) |  | 
**updatedAt** | [**DateTime**](DateTime.md) |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



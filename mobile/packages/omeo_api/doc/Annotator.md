# omeo_api.model.Annotator

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**country** | **String** | ISO 3166-1 alpha-2 | 
**status** | **String** |  | 
**since** | [**DateTime**](DateTime.md) |  | 
**isValidator** | **bool** | Peut trancher les analyses en désaccord (F8) | 
**payoutReady** | **bool** | Profil de paiement vérifié ; sans lui, la file répond 403 payout_method_required (F15) | 
**reliability** | [**AnnotatorReliability**](AnnotatorReliability.md) |  | 
**suspendedReason** | **String** | Motif montré sur l écran de suspension (F14) ; null pour un compte actif | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



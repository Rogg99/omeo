# omeo_api.model.AdminAnnotatorRow

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**name** | **String** | Prénom et initiale | 
**email** | **String** |  | 
**country** | **String** |  | 
**status** | **String** |  | 
**tier** | [**AnnotatorTier**](AnnotatorTier.md) |  | 
**scorePercent** | **int** |  | 
**trendPoints** | **int** | Écart de score avec il y a 7 jours, en points | 
**judgedCount** | **int** |  | 
**weekReviews** | **int** |  | 
**weekCorrect** | **int** | Retours corrects payables de la semaine en cours | 
**weekEarnedCents** | **int** |  | 
**isValidator** | **bool** |  | 
**suspendedReason** | **String** |  | 
**since** | [**DateTime**](DateTime.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



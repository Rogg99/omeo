# omeo_api.model.AnnotationDishSummary

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**key** | **String** |  | 
**label** | **String** |  | 
**thumbUrl** | **String** |  | 
**reviewsCount** | **int** |  | 
**confirmedCount** | **int** |  | 
**correctedCount** | **int** |  | 
**agreementPercent** | **int** | Confirmations / (confirmations + corrections) ; null sans l'un ni l'autre | 
**state** | [**AnnotationDishState**](AnnotationDishState.md) |  | 
**isNew** | **bool** | Premier avis sur ce plat dans la période | 
**daily** | **List&lt;int&gt;** | Avis par jour, du plus ancien à aujourd'hui (week) ; vide pour day | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



# omeo_api.model.AnnotationDishDetail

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
**photos** | [**List&lt;AnnotationDishDetailPhotosInner&gt;**](AnnotationDishDetailPhotosInner.md) | Au plus 20, les plus récentes d'abord | 
**breakdown** | [**AnnotationDishDetailBreakdown**](AnnotationDishDetailBreakdown.md) |  | 
**rules** | [**List&lt;AnnotationDishDetailRulesInner&gt;**](AnnotationDishDetailRulesInner.md) | Règles de confusion actives du pays pour ce plat | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



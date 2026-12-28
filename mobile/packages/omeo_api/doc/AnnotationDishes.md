# omeo_api.model.AnnotationDishes

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**period** | **String** |  | 
**items** | [**List&lt;AnnotationDishSummary&gt;**](AnnotationDishSummary.md) |  | 
**aiAccuracyPercent** | **int** | Part des avis qui confirment l'IA | 
**aiAccuracyTrend** | **int** | Écart en points avec la période précédente (week seulement) | 
**confusions** | [**List&lt;AnnotationDishesConfusionsInner&gt;**](AnnotationDishesConfusionsInner.md) | Paires les plus corrigées, au plus 5 (week seulement) | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



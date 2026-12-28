# omeo_api.model.AnnotationReviewInput

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**verdict** | [**AnnotationVerdict**](AnnotationVerdict.md) |  | 
**correctedDishKey** | **String** |  | [optional] 
**unusableReason** | **String** |  | [optional] 
**durationMs** | **int** | Temps passé sur la carte | [optional] 
**items** | [**List&lt;AnnotationReviewInputItemsInner&gt;**](AnnotationReviewInputItemsInner.md) | Ingrédients corrigés (F6), avec confirm ou wrong_dish ; aliments publiés, sans doublon (400 items.invalid) | [optional] 
**portion** | [**AnnotationPortion**](AnnotationPortion.md) |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



# omeo_api.model.AnnotationDispute

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**analysisId** | **String** |  | 
**photoUrl** | **String** | Photo anonymisée (1 280 px), URL signée de courte durée | 
**thumbUrl** | **String** | Vignette 320 px, URL signée de courte durée | 
**predicted** | [**AnnotationCardPredicted**](AnnotationCardPredicted.md) |  | 
**alternatives** | [**List&lt;AnnotationCardAlternativesInner&gt;**](AnnotationCardAlternativesInner.md) |  | 
**items** | [**List&lt;AnnotationIngredient&gt;**](AnnotationIngredient.md) | Ingrédients reconnus par le scan (F6) | 
**reviewsCount** | **int** |  | 
**disputedAt** | [**DateTime**](DateTime.md) |  | 
**votes** | [**List&lt;AnnotationVote&gt;**](AnnotationVote.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



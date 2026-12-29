# omeo_api.model.AdminAnnotatorDetail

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
**history** | [**List&lt;AdminAnnotatorDetailAllOfHistory&gt;**](AdminAnnotatorDetailAllOfHistory.md) |  | 
**breakdown** | [**AdminAnnotatorDetailAllOfBreakdown**](AdminAnnotatorDetailAllOfBreakdown.md) |  | 
**controlRatePercent** | **int** |  | 
**weakDishes** | [**List&lt;AdminAnnotatorDetailAllOfWeakDishes&gt;**](AdminAnnotatorDetailAllOfWeakDishes.md) |  | 
**medianReviewMs** | **int** |  | 
**warnings** | [**List&lt;AdminAnnotatorDetailAllOfWarnings&gt;**](AdminAnnotatorDetailAllOfWarnings.md) |  | 
**events** | [**List&lt;AdminAnnotatorDetailAllOfEvents&gt;**](AdminAnnotatorDetailAllOfEvents.md) | Changements de palier et actions de l'équipe (journal d'audit) | 
**statements** | [**List&lt;AdminPayrollStatement&gt;**](AdminPayrollStatement.md) |  | 
**adjustments** | [**List&lt;AdminAnnotatorDetailAllOfAdjustments&gt;**](AdminAnnotatorDetailAllOfAdjustments.md) |  | 
**payout** | [**AdminPayoutSummary**](AdminPayoutSummary.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



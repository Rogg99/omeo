# omeo_api.model.AdminPayrollRow

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**weekStart** | [**DateTime**](DateTime.md) |  | 
**weekEnd** | [**DateTime**](DateTime.md) |  | 
**correctCount** | **int** |  | 
**earnedCents** | **int** |  | 
**carriedInCents** | **int** | Cumul sous le minimum repris de la semaine précédente | 
**adjustmentCents** | **int** | Régularisation visible (fraude, erreur) | 
**totalCents** | **int** |  | 
**status** | [**PayrollStatementStatus**](PayrollStatementStatus.md) |  | 
**id** | **String** |  | 
**overCap** | **bool** |  | 
**payoutChanged** | **bool** |  | 
**payment** | [**AdminPayrollStatementAllOfPayment**](AdminPayrollStatementAllOfPayment.md) |  | 
**cancelledPayments** | **int** |  | 
**annotator** | [**AdminPayrollRowAllOfAnnotator**](AdminPayrollRowAllOfAnnotator.md) |  | 
**payout** | [**AdminPayoutSummary**](AdminPayoutSummary.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



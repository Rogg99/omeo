# omeo_api.model.AnnotatorPayrollWeek

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**start** | [**DateTime**](DateTime.md) |  | 
**end** | [**DateTime**](DateTime.md) |  | 
**correct** | **int** | Retours corrects payables jugés cette semaine | 
**pending** | **int** | Avis pas encore jugés, comptés la semaine de leur verdict | 
**notCounted** | **int** | Jugés faux, trop rapides ou donnés hors 🟢 🟡 | 
**earnedCents** | **int** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



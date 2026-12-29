# omeo_api.model.MarketingMoment

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**code** | **String** |  | 
**kind** | [**MarketingMomentKind**](MarketingMomentKind.md) |  | 
**title** | **Map&lt;String, String&gt;** | Admin uniquement. Clés = codes de langue. | 
**message** | **Map&lt;String, String&gt;** | Admin uniquement. Clés = codes de langue. | 
**countries** | **List&lt;String&gt;** |  | 
**startsOn** | [**DateTime**](DateTime.md) |  | 
**endsOn** | [**DateTime**](DateTime.md) |  | 
**isLunar** | **bool** | Date indicative, à confirmer selon l'observation | 
**religious** | **bool** |  | 
**weight** | **int** |  | 
**deeplink** | **String** |  | 
**status** | **String** |  | 
**stepsDone** | **List&lt;String&gt;** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



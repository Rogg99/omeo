# omeo_api.model.MarketingAsset

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**template** | **String** |  | 
**kind** | [**MarketingAssetKind**](MarketingAssetKind.md) |  | 
**locale** | [**Locale**](Locale.md) |  | 
**country** | **String** |  | 
**moment** | **String** |  | 
**texts** | **Map&lt;String, String&gt;** |  | 
**status** | [**MarketingAssetStatus**](MarketingAssetStatus.md) |  | 
**checkReport** | [**MarketingAssetCheckReport**](MarketingAssetCheckReport.md) |  | 
**hasSvg** | **bool** |  | 
**storyboard** | [**List&lt;MarketingAssetStoryboardInner&gt;**](MarketingAssetStoryboardInner.md) |  | 
**subtitles** | **String** | Sous-titres SRT | 
**fileKey** | **String** | Rendu final (PNG, PDF, MP4), vide tant que le worker de rendu n'est pas passé | 
**createdAt** | [**DateTime**](DateTime.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



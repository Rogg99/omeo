# omeo_api.model.AdminPlan

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**code** | **String** |  | [optional] 
**name** | **Map&lt;String, String&gt;** | Admin uniquement. Clés = codes de langue. | [optional] 
**priceCents** | **int** |  | [optional] 
**interval** | **String** |  | [optional] 
**isFeatured** | **bool** |  | [optional] 
**isPublic** | **bool** | Affichée dans le catalogue public (site, app). | [optional] 
**storeProductIds** | [**PlanCatalogPlansInnerStoreProductIds**](PlanCatalogPlansInnerStoreProductIds.md) |  | [optional] 
**webProductIds** | [**AdminPlanWebProductIds**](AdminPlanWebProductIds.md) |  | [optional] 
**active** | **bool** |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



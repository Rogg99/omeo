# omeo_api.model.CancelFlowResult

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**reason** | **String** | Motif donné | 
**offerKind** | [**RetentionOfferKind**](RetentionOfferKind.md) |  | 
**offer** | [**RetentionOfferOffer**](RetentionOfferOffer.md) |  | 
**status** | **String** |  | 
**expiresAt** | [**DateTime**](DateTime.md) |  | 
**canCancel** | **bool** | Toujours vrai : la résiliation n'est jamais bloquée | 
**manageUrl** | **String** | Page de gestion de l'abonnement du store, vide pour le site | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



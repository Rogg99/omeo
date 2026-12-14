# omeo_api.model.BlogComment

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**parentId** | **String** |  | 
**author** | [**BlogCommentAuthor**](BlogCommentAuthor.md) | null si supprimé | 
**body** | **String** | Texte brut ; vide si supprimé | 
**status** | **String** | `pending` : visible de son auteur seulement | 
**isMine** | **bool** |  | 
**liked** | **bool** |  | 
**likesCount** | **int** |  | 
**repliesCount** | **int** |  | 
**replyToName** | **String** | Personne mentionnée (réponse à une réponse) | 
**edited** | **bool** |  | 
**canEdit** | **bool** | Auteur et moins de 15 minutes | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**replies** | [**List&lt;BlogComment&gt;**](BlogComment.md) | Racines de la liste seulement : les 2 premières réponses | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



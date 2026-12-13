# omeo_api.model.AdminBlogTopic

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**title** | **String** |  | 
**keyword** | **String** |  | 
**pillar** | [**AdminBlogTopicPillar**](AdminBlogTopicPillar.md) |  | 
**status** | **String** |  | 
**note** | **String** | Motif d'échec ou de rejet, ou baisse de clics pour une mise à jour | 
**attempts** | **int** |  | 
**sourcesCount** | **int** |  | 
**refreshOf** | [**AdminBlogTopicArticle**](AdminBlogTopicArticle.md) | Article publié à mettre à jour | 
**article** | [**AdminBlogTopicArticle**](AdminBlogTopicArticle.md) | Brouillon ou article rédigé par le bot | 
**createdAt** | [**DateTime**](DateTime.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



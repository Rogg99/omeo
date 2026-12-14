# omeo_api.model.BlogArticle

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**slug** | **String** | Adresse dans la langue servie | 
**locale** | **String** | Langue du texte servi | 
**pillar** | [**BlogPillarRef**](BlogPillarRef.md) |  | 
**title** | **String** |  | 
**excerpt** | **String** |  | 
**cover** | [**Image**](Image.md) |  | 
**coverAlt** | **String** |  | 
**readingMinutes** | **int** |  | 
**publishedAt** | [**DateTime**](DateTime.md) |  | 
**updatedAt** | [**DateTime**](DateTime.md) |  | 
**likesCount** | **int** |  | 
**commentsCount** | **int** | Commentaires et réponses visibles | 
**locales** | **List&lt;String&gt;** | Langues rédigées (les autres sont servies par repli) | 
**slugs** | **Map&lt;String, String&gt;** | Adresse de l'article par langue rédigée (clés = codes de langue) | 
**coverCredit** | [**BlogArticleAllOfCoverCredit**](BlogArticleAllOfCoverCredit.md) |  | [optional] 
**body** | **String** | Markdown, titres à partir de ## | 
**keyPoints** | **List&lt;String&gt;** |  | 
**faq** | [**List&lt;BlogArticleAllOfFaq&gt;**](BlogArticleAllOfFaq.md) |  | 
**quotes** | [**List&lt;BlogArticleAllOfQuotes&gt;**](BlogArticleAllOfQuotes.md) |  | 
**sources** | [**List&lt;BlogArticleAllOfSources&gt;**](BlogArticleAllOfSources.md) |  | 
**seo** | [**BlogArticleAllOfSeo**](BlogArticleAllOfSeo.md) |  | 
**authorName** | **String** |  | 
**reviewedByName** | **String** |  | 
**related** | [**List&lt;BlogArticleSummary&gt;**](BlogArticleSummary.md) |  | 
**liked** | **bool** | Le lecteur connecté aime l'article (false si anonyme) | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



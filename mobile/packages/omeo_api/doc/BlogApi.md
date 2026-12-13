# omeo_api.api.BlogApi

## Load the API package
```dart
import 'package:omeo_api/api.dart';
```

All URIs are relative to *http://api.localhost/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createBlogComment**](BlogApi.md#createblogcomment) | **POST** /blog/articles/{slug}/comments | Commenter, ou répondre (&#x60;parent_id&#x60;)
[**deleteBlogComment**](BlogApi.md#deleteblogcomment) | **DELETE** /blog/comments/{id} | Supprimer son commentaire (une racine qui a des réponses devient « Commentaire supprimé »)
[**getBlogArticle**](BlogApi.md#getblogarticle) | **GET** /blog/articles/{slug} | Article (adresse dans l&#39;une des langues rédigées)
[**getBlogSitemap**](BlogApi.md#getblogsitemap) | **GET** /blog/sitemap | Adresses de tous les articles parus (plan du site)
[**likeBlogArticle**](BlogApi.md#likeblogarticle) | **PUT** /blog/articles/{slug}/like | Aimer un article (idempotent)
[**likeBlogComment**](BlogApi.md#likeblogcomment) | **PUT** /blog/comments/{id}/like | Aimer un commentaire (idempotent)
[**listBlogArticles**](BlogApi.md#listblogarticles) | **GET** /blog/articles | Articles parus, du plus récent au plus ancien
[**listBlogCommentReplies**](BlogApi.md#listblogcommentreplies) | **GET** /blog/comments/{id}/replies | Toutes les réponses d&#39;un commentaire racine (ordre chronologique, 200 au plus)
[**listBlogComments**](BlogApi.md#listblogcomments) | **GET** /blog/articles/{slug}/comments | Commentaires racines (du plus récent au plus ancien), avec leurs 2 premières réponses
[**listBlogPillars**](BlogApi.md#listblogpillars) | **GET** /blog/pillars | Piliers du blog, avec leur nombre d&#39;articles parus
[**listHomeBlogArticles**](BlogApi.md#listhomeblogarticles) | **GET** /blog/articles/home | Les 8 derniers articles (carrousel de l&#39;accueil)
[**reportBlogComment**](BlogApi.md#reportblogcomment) | **POST** /blog/comments/{id}/report | Signaler un commentaire (masqué au 3e signalement, en attente de modération)
[**unlikeBlogArticle**](BlogApi.md#unlikeblogarticle) | **DELETE** /blog/articles/{slug}/like | Retirer son like (idempotent)
[**unlikeBlogComment**](BlogApi.md#unlikeblogcomment) | **DELETE** /blog/comments/{id}/like | Retirer son like d&#39;un commentaire (idempotent)
[**updateBlogComment**](BlogApi.md#updateblogcomment) | **PATCH** /blog/comments/{id} | Modifier son commentaire (15 minutes après sa création)


# **createBlogComment**
> BlogComment createBlogComment(slug, createBlogCommentRequest)

Commenter, ou répondre (`parent_id`)

Email vérifié requis. 5 par minute et 50 par jour. Répondre à une réponse rattache au commentaire racine et mentionne son auteur (`reply_to_name`). Un texte suspect (lien, mot interdit, spam) est créé `pending` : visible de son auteur seulement. L'auteur du commentaire visé reçoit une notification `blog_reply`. 

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String slug = slug_example; // String | 
final CreateBlogCommentRequest createBlogCommentRequest = ; // CreateBlogCommentRequest | 

try {
    final response = api.createBlogComment(slug, createBlogCommentRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->createBlogComment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **slug** | **String**|  | 
 **createBlogCommentRequest** | [**CreateBlogCommentRequest**](CreateBlogCommentRequest.md)|  | 

### Return type

[**BlogComment**](BlogComment.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteBlogComment**
> deleteBlogComment(id)

Supprimer son commentaire (une racine qui a des réponses devient « Commentaire supprimé »)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.deleteBlogComment(id);
} on DioException catch (e) {
    print('Exception when calling BlogApi->deleteBlogComment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getBlogArticle**
> BlogArticle getBlogArticle(slug)

Article (adresse dans l'une des langues rédigées)

Texte dans la langue demandée si elle est rédigée, sinon en anglais puis en français (`locale` indique la langue servie).

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String slug = slug_example; // String | 

try {
    final response = api.getBlogArticle(slug);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->getBlogArticle: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **slug** | **String**|  | 

### Return type

[**BlogArticle**](BlogArticle.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getBlogSitemap**
> List<GetBlogSitemap200ResponseInner> getBlogSitemap()

Adresses de tous les articles parus (plan du site)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();

try {
    final response = api.getBlogSitemap();
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->getBlogSitemap: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List&lt;GetBlogSitemap200ResponseInner&gt;**](GetBlogSitemap200ResponseInner.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **likeBlogArticle**
> BlogLikeState likeBlogArticle(slug)

Aimer un article (idempotent)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String slug = slug_example; // String | 

try {
    final response = api.likeBlogArticle(slug);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->likeBlogArticle: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **slug** | **String**|  | 

### Return type

[**BlogLikeState**](BlogLikeState.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **likeBlogComment**
> BlogLikeState likeBlogComment(id)

Aimer un commentaire (idempotent)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.likeBlogComment(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->likeBlogComment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**BlogLikeState**](BlogLikeState.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listBlogArticles**
> ListBlogArticles200Response listBlogArticles(pillar, cursor, limit)

Articles parus, du plus récent au plus ancien

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String pillar = pillar_example; // String | Slug du pilier
final String cursor = cursor_example; // String | 
final int limit = 56; // int | 

try {
    final response = api.listBlogArticles(pillar, cursor, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->listBlogArticles: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **pillar** | **String**| Slug du pilier | [optional] 
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ListBlogArticles200Response**](ListBlogArticles200Response.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listBlogCommentReplies**
> List<BlogComment> listBlogCommentReplies(id)

Toutes les réponses d'un commentaire racine (ordre chronologique, 200 au plus)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.listBlogCommentReplies(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->listBlogCommentReplies: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**List&lt;BlogComment&gt;**](BlogComment.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listBlogComments**
> ListBlogComments200Response listBlogComments(slug, cursor, limit)

Commentaires racines (du plus récent au plus ancien), avec leurs 2 premières réponses

Public. Connecté, `liked` et `is_mine` sont renseignés et le lecteur voit aussi ses commentaires en attente.

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String slug = slug_example; // String | 
final String cursor = cursor_example; // String | 
final int limit = 56; // int | 

try {
    final response = api.listBlogComments(slug, cursor, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->listBlogComments: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **slug** | **String**|  | 
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ListBlogComments200Response**](ListBlogComments200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listBlogPillars**
> List<BlogPillar> listBlogPillars()

Piliers du blog, avec leur nombre d'articles parus

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();

try {
    final response = api.listBlogPillars();
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->listBlogPillars: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List&lt;BlogPillar&gt;**](BlogPillar.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listHomeBlogArticles**
> List<BlogArticleSummary> listHomeBlogArticles()

Les 8 derniers articles (carrousel de l'accueil)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();

try {
    final response = api.listHomeBlogArticles();
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->listHomeBlogArticles: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List&lt;BlogArticleSummary&gt;**](BlogArticleSummary.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reportBlogComment**
> reportBlogComment(id, reportBlogCommentRequest)

Signaler un commentaire (masqué au 3e signalement, en attente de modération)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ReportBlogCommentRequest reportBlogCommentRequest = ; // ReportBlogCommentRequest | 

try {
    api.reportBlogComment(id, reportBlogCommentRequest);
} on DioException catch (e) {
    print('Exception when calling BlogApi->reportBlogComment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **reportBlogCommentRequest** | [**ReportBlogCommentRequest**](ReportBlogCommentRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unlikeBlogArticle**
> BlogLikeState unlikeBlogArticle(slug)

Retirer son like (idempotent)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String slug = slug_example; // String | 

try {
    final response = api.unlikeBlogArticle(slug);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->unlikeBlogArticle: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **slug** | **String**|  | 

### Return type

[**BlogLikeState**](BlogLikeState.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unlikeBlogComment**
> BlogLikeState unlikeBlogComment(id)

Retirer son like d'un commentaire (idempotent)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.unlikeBlogComment(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->unlikeBlogComment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**BlogLikeState**](BlogLikeState.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateBlogComment**
> BlogComment updateBlogComment(id, updateBlogCommentRequest)

Modifier son commentaire (15 minutes après sa création)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBlogApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final UpdateBlogCommentRequest updateBlogCommentRequest = ; // UpdateBlogCommentRequest | 

try {
    final response = api.updateBlogComment(id, updateBlogCommentRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BlogApi->updateBlogComment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **updateBlogCommentRequest** | [**UpdateBlogCommentRequest**](UpdateBlogCommentRequest.md)|  | 

### Return type

[**BlogComment**](BlogComment.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


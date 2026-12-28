# omeo_api.api.AnnotationApi

## Load the API package
```dart
import 'package:omeo_api/api.dart';
```

All URIs are relative to *http://api.localhost/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**acceptAnnotatorInvitation**](AnnotationApi.md#acceptannotatorinvitation) | **POST** /annotation/invitations/accept | Devient annotateur avec un code d&#39;invitation (usage unique, rattaché à un pays)
[**getAnnotationDish**](AnnotationApi.md#getannotationdish) | **GET** /annotation/dishes/{key} | Détail d&#39;un plat sur la période (F3) - galerie, répartition des avis, règles actives
[**getAnnotationQueue**](AnnotationApi.md#getannotationqueue) | **GET** /annotation/queue | Prochaines cartes de la file (F4, F9) dans le pays de l&#39;annotateur
[**getAnnotator**](AnnotationApi.md#getannotator) | **GET** /annotation/me | Profil d&#39;annotateur du compte connecté (pays, statut)
[**listAnnotationDishCandidates**](AnnotationApi.md#listannotationdishcandidates) | **GET** /annotation/dishes/{key}/candidates | Plats proches pour corriger une prédiction (F5, étapes 2 et 3), sans texte libre
[**listAnnotationDishes**](AnnotationApi.md#listannotationdishes) | **GET** /annotation/dishes | Plats ayant reçu des avis d&#39;annotateurs sur la période (F1, F2), dans le pays de l&#39;annotateur
[**putAnnotationReview**](AnnotationApi.md#putannotationreview) | **PUT** /annotation/analyses/{id}/review | Avis d&#39;un annotateur sur une analyse (remplace son avis précédent)


# **acceptAnnotatorInvitation**
> Annotator acceptAnnotatorInvitation(acceptAnnotatorInvitationRequest)

Devient annotateur avec un code d'invitation (usage unique, rattaché à un pays)

Même erreur (400 `code.invalid`) que le code soit inconnu, expiré, révoqué ou déjà utilisé. 409 `already_annotator` si le compte est déjà annotateur. 10 essais par heure. 

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final AcceptAnnotatorInvitationRequest acceptAnnotatorInvitationRequest = ; // AcceptAnnotatorInvitationRequest | 

try {
    final response = api.acceptAnnotatorInvitation(acceptAnnotatorInvitationRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->acceptAnnotatorInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **acceptAnnotatorInvitationRequest** | [**AcceptAnnotatorInvitationRequest**](AcceptAnnotatorInvitationRequest.md)|  | 

### Return type

[**Annotator**](Annotator.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAnnotationDish**
> AnnotationDishDetail getAnnotationDish(key, period, tz)

Détail d'un plat sur la période (F3) - galerie, répartition des avis, règles actives

404 si le plat n'a reçu aucun avis d'annotateur sur la période dans le pays.

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final String key = key_example; // String | 
final String period = period_example; // String | 
final String tz = tz_example; // String | Fuseau IANA du téléphone (« aujourd'hui » commence à minuit local)

try {
    final response = api.getAnnotationDish(key, period, tz);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->getAnnotationDish: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **key** | **String**|  | 
 **period** | **String**|  | [optional] [default to 'day']
 **tz** | **String**| Fuseau IANA du téléphone (« aujourd'hui » commence à minuit local) | [optional] [default to 'UTC']

### Return type

[**AnnotationDishDetail**](AnnotationDishDetail.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAnnotationQueue**
> GetAnnotationQueue200Response getAnnotationQueue(dish, limit)

Prochaines cartes de la file (F4, F9) dans le pays de l'annotateur

Analyses peu sûres d'abord, puis proches du consensus, puis en désaccord. Jamais une analyse déjà notée par l'annotateur, ni l'une de ses propres photos ; les votes des autres ne sont pas exposés. Les URL de photo sont signées et de courte durée. 

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final String dish = dish_example; // String | Clé du plat prédit (file filtrée)
final int limit = 56; // int | 

try {
    final response = api.getAnnotationQueue(dish, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->getAnnotationQueue: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **dish** | **String**| Clé du plat prédit (file filtrée) | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**GetAnnotationQueue200Response**](GetAnnotationQueue200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAnnotator**
> Annotator getAnnotator()

Profil d'annotateur du compte connecté (pays, statut)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();

try {
    final response = api.getAnnotator();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->getAnnotator: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Annotator**](Annotator.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listAnnotationDishCandidates**
> AnnotationCandidates listAnnotationDishCandidates(key)

Plats proches pour corriger une prédiction (F5, étapes 2 et 3), sans texte libre

Fiches du pays puis de sa région, celles de la même famille que le plat prédit en tête.

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final String key = key_example; // String | 

try {
    final response = api.listAnnotationDishCandidates(key);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->listAnnotationDishCandidates: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **key** | **String**|  | 

### Return type

[**AnnotationCandidates**](AnnotationCandidates.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listAnnotationDishes**
> AnnotationDishes listAnnotationDishes(period, tz)

Plats ayant reçu des avis d'annotateurs sur la période (F1, F2), dans le pays de l'annotateur

Les plus discutés d'abord. `day` = depuis minuit local ; `week` = 7 jours glissants, avec avis par jour (`daily`), tendance du taux de bonnes reconnaissances de l'IA (points, contre les 7 jours précédents) et confusions les plus fréquentes. Vignettes : copies anonymisées, jamais les photos de l'annotateur. 

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final String period = period_example; // String | 
final String tz = tz_example; // String | Fuseau IANA du téléphone (« aujourd'hui » commence à minuit local)

try {
    final response = api.listAnnotationDishes(period, tz);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->listAnnotationDishes: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **period** | **String**|  | [optional] [default to 'day']
 **tz** | **String**| Fuseau IANA du téléphone (« aujourd'hui » commence à minuit local) | [optional] [default to 'UTC']

### Return type

[**AnnotationDishes**](AnnotationDishes.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putAnnotationReview**
> AnnotationReview putAnnotationReview(id, annotationReviewInput)

Avis d'un annotateur sur une analyse (remplace son avis précédent)

`wrong_dish` exige `corrected_dish_key`, choisi parmi les alternatives de la carte ou les plats proposés (400 `corrected_dish_key.invalid` sinon) ; `unusable` exige `unusable_reason`. 404 si l'analyse n'est plus dans la file de l'annotateur. 60 avis par minute. 

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AnnotationReviewInput annotationReviewInput = ; // AnnotationReviewInput | 

try {
    final response = api.putAnnotationReview(id, annotationReviewInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->putAnnotationReview: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **annotationReviewInput** | [**AnnotationReviewInput**](AnnotationReviewInput.md)|  | 

### Return type

[**AnnotationReview**](AnnotationReview.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


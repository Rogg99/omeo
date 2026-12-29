# omeo_api.api.MarketingApi

## Load the API package
```dart
import 'package:omeo_api/api.dart';
```

All URIs are relative to *http://api.localhost/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**answerRetentionOffer**](MarketingApi.md#answerretentionoffer) | **POST** /me/retention-offers/{id} | Accepte ou refuse une offre de rétention (jours offerts ajoutés tout de suite)
[**answerSurvey**](MarketingApi.md#answersurvey) | **POST** /me/survey | Répond à la question de satisfaction (0 à 10, commentaire facultatif)
[**getRetentionOffer**](MarketingApi.md#getretentionoffer) | **GET** /me/retention-offer | Offre de rétention en cours (lien de la notification), ou null
[**getSurvey**](MarketingApi.md#getsurvey) | **GET** /me/survey | La question de satisfaction est-elle due (J30 puis tous les 3 mois) ?
[**getWeeklyCard**](MarketingApi.md#getweeklycard) | **GET** /me/weekly-card | Carte de la semaine, partageable (usage seulement, aucun chiffre de santé)
[**getYearReview**](MarketingApi.md#getyearreview) | **GET** /me/year-review | Bilan de l&#39;année (repas, jours suivis, meilleure série, plats préférés)
[**recordAttribution**](MarketingApi.md#recordattribution) | **POST** /me/attribution | Provenance de l&#39;usager (lien suivi, UTM, référent du store), enregistrée une seule fois
[**resolveTrackedLink**](MarketingApi.md#resolvetrackedlink) | **GET** /links/{slug} | Destination d&#39;un lien suivi (clic compté), avec ses paramètres UTM ; le site redirige
[**startCancelFlow**](MarketingApi.md#startcancelflow) | **POST** /me/subscription/cancel-flow | Avant de partir — motif de départ, offre adaptée (une par an) ; la résiliation reste toujours possible
[**unsubscribePartner**](MarketingApi.md#unsubscribepartner) | **POST** /partners/unsubscribe | Un partenaire ne reçoit plus de message (lien signé de l&#39;email)


# **answerRetentionOffer**
> RetentionOffer answerRetentionOffer(id, answerRetentionOfferRequest)

Accepte ou refuse une offre de rétention (jours offerts ajoutés tout de suite)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getMarketingApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AnswerRetentionOfferRequest answerRetentionOfferRequest = ; // AnswerRetentionOfferRequest | 

try {
    final response = api.answerRetentionOffer(id, answerRetentionOfferRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->answerRetentionOffer: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **answerRetentionOfferRequest** | [**AnswerRetentionOfferRequest**](AnswerRetentionOfferRequest.md)|  | 

### Return type

[**RetentionOffer**](RetentionOffer.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **answerSurvey**
> answerSurvey(surveyInput)

Répond à la question de satisfaction (0 à 10, commentaire facultatif)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getMarketingApi();
final SurveyInput surveyInput = ; // SurveyInput | 

try {
    api.answerSurvey(surveyInput);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->answerSurvey: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **surveyInput** | [**SurveyInput**](SurveyInput.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getRetentionOffer**
> GetRetentionOffer200Response getRetentionOffer()

Offre de rétention en cours (lien de la notification), ou null

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getMarketingApi();

try {
    final response = api.getRetentionOffer();
    print(response);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->getRetentionOffer: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**GetRetentionOffer200Response**](GetRetentionOffer200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getSurvey**
> GetSurvey200Response getSurvey()

La question de satisfaction est-elle due (J30 puis tous les 3 mois) ?

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getMarketingApi();

try {
    final response = api.getSurvey();
    print(response);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->getSurvey: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**GetSurvey200Response**](GetSurvey200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getWeeklyCard**
> WeeklyCard getWeeklyCard()

Carte de la semaine, partageable (usage seulement, aucun chiffre de santé)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getMarketingApi();

try {
    final response = api.getWeeklyCard();
    print(response);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->getWeeklyCard: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**WeeklyCard**](WeeklyCard.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getYearReview**
> YearReview getYearReview(year)

Bilan de l'année (repas, jours suivis, meilleure série, plats préférés)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getMarketingApi();
final int year = 56; // int | 

try {
    final response = api.getYearReview(year);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->getYearReview: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **year** | **int**|  | [optional] 

### Return type

[**YearReview**](YearReview.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **recordAttribution**
> recordAttribution(attributionInput)

Provenance de l'usager (lien suivi, UTM, référent du store), enregistrée une seule fois

Premier contact seulement ; un second appel ne change rien. À envoyer au premier lancement après l'inscription.

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getMarketingApi();
final AttributionInput attributionInput = ; // AttributionInput | 

try {
    api.recordAttribution(attributionInput);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->recordAttribution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **attributionInput** | [**AttributionInput**](AttributionInput.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resolveTrackedLink**
> CreateBillingPortal201Response resolveTrackedLink(slug)

Destination d'un lien suivi (clic compté), avec ses paramètres UTM ; le site redirige

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getMarketingApi();
final String slug = slug_example; // String | 

try {
    final response = api.resolveTrackedLink(slug);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->resolveTrackedLink: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **slug** | **String**|  | 

### Return type

[**CreateBillingPortal201Response**](CreateBillingPortal201Response.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **startCancelFlow**
> CancelFlowResult startCancelFlow(cancelFlowInput)

Avant de partir — motif de départ, offre adaptée (une par an) ; la résiliation reste toujours possible

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getMarketingApi();
final CancelFlowInput cancelFlowInput = ; // CancelFlowInput | 

try {
    final response = api.startCancelFlow(cancelFlowInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->startCancelFlow: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cancelFlowInput** | [**CancelFlowInput**](CancelFlowInput.md)|  | 

### Return type

[**CancelFlowResult**](CancelFlowResult.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unsubscribePartner**
> unsubscribePartner(unsubscribePartnerRequest)

Un partenaire ne reçoit plus de message (lien signé de l'email)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getMarketingApi();
final UnsubscribePartnerRequest unsubscribePartnerRequest = ; // UnsubscribePartnerRequest | 

try {
    api.unsubscribePartner(unsubscribePartnerRequest);
} on DioException catch (e) {
    print('Exception when calling MarketingApi->unsubscribePartner: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **unsubscribePartnerRequest** | [**UnsubscribePartnerRequest**](UnsubscribePartnerRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


# omeo_api.api.AdminMarketingApi

## Load the API package
```dart
import 'package:omeo_api/api.dart';
```

All URIs are relative to *http://api.localhost/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**adminAdCampaignAction**](AdminMarketingApi.md#adminadcampaignaction) | **POST** /admin/marketing/ads/{id} | Pause, reprise, fin, ou dépense d&#39;un jour (pause automatique possible) ; journalisé
[**adminCreateAdCampaign**](AdminMarketingApi.md#admincreateadcampaign) | **POST** /admin/marketing/ads | Crée une campagne (segment agrégé) ; active dans le plafond et un pays ouvert, sinon décision de l&#39;opérateur ; journalisé
[**adminCreateAnnouncement**](AdminMarketingApi.md#admincreateannouncement) | **POST** /admin/marketing/announcements | Prépare l&#39;annonce d&#39;une version (notes contrôlées par les garde-fous) ; journalisé
[**adminCreateMoment**](AdminMarketingApi.md#admincreatemoment) | **POST** /admin/marketing/moments | Ajoute un temps fort (pays vides &#x3D; tous) ; journalisé
[**adminCreatePartner**](AdminMarketingApi.md#admincreatepartner) | **POST** /admin/marketing/partners | Ajoute un prospect (coordonnées professionnelles publiques seulement) ; journalisé
[**adminCreateTrackedLink**](AdminMarketingApi.md#admincreatetrackedlink) | **POST** /admin/marketing/links | Crée un lien suivi (affiche, créateur, campagne) ; journalisé
[**adminFreezeCountry**](AdminMarketingApi.md#adminfreezecountry) | **POST** /admin/marketing/freezes | Suspend immédiatement tout envoi et toute publication d&#39;un pays ; journalisé
[**adminGetMarketingAssetSvg**](AdminMarketingApi.md#admingetmarketingassetsvg) | **GET** /admin/marketing/assets/{id} | Aperçu SVG d&#39;un visuel (CSP stricte, sans script)
[**adminGetPartnerDashboard**](AdminMarketingApi.md#admingetpartnerdashboard) | **GET** /admin/marketing/partners/{id} | Fiche et tableau de bord agrégé d&#39;un partenaire
[**adminLiftCountryFreeze**](AdminMarketingApi.md#adminliftcountryfreeze) | **DELETE** /admin/marketing/freezes/{country} | Lève la suspension d&#39;un pays (décision de l&#39;opérateur) ; journalisé
[**adminListAdCampaigns**](AdminMarketingApi.md#adminlistadcampaigns) | **GET** /admin/marketing/ads | Campagnes publicitaires (budget, dépense, installations, abonnés attribués)
[**adminListAnnouncements**](AdminMarketingApi.md#adminlistannouncements) | **GET** /admin/marketing/announcements | Annonces de version
[**adminListCountryFreezes**](AdminMarketingApi.md#adminlistcountryfreezes) | **GET** /admin/marketing/freezes | Suspensions de pays (crise, deuil national)
[**adminListMarketingAssets**](AdminMarketingApi.md#adminlistmarketingassets) | **GET** /admin/marketing/assets | Pièces du studio (visuels, vidéos), filtrables par état
[**adminListMarketingDecisions**](AdminMarketingApi.md#adminlistmarketingdecisions) | **GET** /admin/marketing/decisions | Journal des décisions du moteur (🟢🟡🟠🔴), filtrable par issue et par niveau
[**adminListMarketingTemplates**](AdminMarketingApi.md#adminlistmarketingtemplates) | **GET** /admin/marketing/templates | Modèles de marque du studio (validés ou non)
[**adminListMoments**](AdminMarketingApi.md#adminlistmoments) | **GET** /admin/marketing/moments | Temps forts du calendrier (par année)
[**adminListPartners**](AdminMarketingApi.md#adminlistpartners) | **GET** /admin/marketing/partners | Partenaires et prospects, par score
[**adminListPublications**](AdminMarketingApi.md#adminlistpublications) | **GET** /admin/marketing/publications | Publications programmées, publiées ou en file manuelle, avec leurs mesures
[**adminListRetentionCases**](AdminMarketingApi.md#adminlistretentioncases) | **GET** /admin/marketing/retention | Parcours de rétention (avant de partir, résiliations des stores, alternatives au remboursement)
[**adminListTrackedLinks**](AdminMarketingApi.md#adminlisttrackedlinks) | **GET** /admin/marketing/links | Liens suivis (clics, inscriptions)
[**adminMarketingListening**](AdminMarketingApi.md#adminmarketinglistening) | **GET** /admin/marketing/listening | Écoute des usagers (satisfaction sur 90 jours, rapports mensuels, ambassadeurs, fondateurs)
[**adminMarketingOverview**](AdminMarketingApi.md#adminmarketingoverview) | **GET** /admin/marketing/overview | Vue d&#39;ensemble sur 30 jours (entonnoir, provenances, sollicitations, risque, décisions en attente, rétention)
[**adminProduceMarketingAsset**](AdminMarketingApi.md#adminproducemarketingasset) | **POST** /admin/marketing/assets | Produit une pièce hors série à partir d&#39;un modèle (contrôlée ; 🟠 puis 🔴 après deux refus) ; journalisé
[**adminPublicationAction**](AdminMarketingApi.md#adminpublicationaction) | **POST** /admin/marketing/publications/{id} | Marque publiée à la main, saisit les vues, ou annule ; journalisé
[**adminResolveMarketingDecision**](AdminMarketingApi.md#adminresolvemarketingdecision) | **POST** /admin/marketing/decisions/{id} | L&#39;opérateur approuve (l&#39;action est exécutée) ou refuse une décision critique ; journalisé
[**adminReviseMarketingAsset**](AdminMarketingApi.md#adminrevisemarketingasset) | **PATCH** /admin/marketing/assets/{id} | Nouvelle version des textes d&#39;une pièce, recontrôlée ; journalisé
[**adminSchedulePublication**](AdminMarketingApi.md#adminschedulepublication) | **POST** /admin/marketing/publications | Programme une pièce approuvée sur un canal (lien suivi créé, variante A ou B) ; journalisé
[**adminSeedMoments**](AdminMarketingApi.md#adminseedmoments) | **POST** /admin/marketing/moments/seed | Pose les temps forts d&#39;une année (dates fixes, lunaires indicatives, Black Friday) sans rien écraser
[**adminSendAnnouncement**](AdminMarketingApi.md#adminsendannouncement) | **POST** /admin/marketing/announcements/{id}/send | Envoie « Nouveau dans Omeo » aux usagers des pays concernés (une fois) ; journalisé
[**adminUpdateMoment**](AdminMarketingApi.md#adminupdatemoment) | **PATCH** /admin/marketing/moments/{id} | Corrige un temps fort (une date corrigée n&#39;est plus lunaire) ou le suspend ; journalisé
[**adminUpdatePartner**](AdminMarketingApi.md#adminupdatepartner) | **PATCH** /admin/marketing/partners/{id} | Met à jour un partenaire ; passer à &#x60;agreed&#x60; ouvre une décision de l&#39;opérateur ; journalisé


# **adminAdCampaignAction**
> AdCampaign adminAdCampaignAction(id, adminAdCampaignActionRequest)

Pause, reprise, fin, ou dépense d'un jour (pause automatique possible) ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AdminAdCampaignActionRequest adminAdCampaignActionRequest = ; // AdminAdCampaignActionRequest | 

try {
    final response = api.adminAdCampaignAction(id, adminAdCampaignActionRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminAdCampaignAction: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **adminAdCampaignActionRequest** | [**AdminAdCampaignActionRequest**](AdminAdCampaignActionRequest.md)|  | 

### Return type

[**AdCampaign**](AdCampaign.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminCreateAdCampaign**
> AdCampaign adminCreateAdCampaign(adCampaignInput)

Crée une campagne (segment agrégé) ; active dans le plafond et un pays ouvert, sinon décision de l'opérateur ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final AdCampaignInput adCampaignInput = ; // AdCampaignInput | 

try {
    final response = api.adminCreateAdCampaign(adCampaignInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminCreateAdCampaign: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **adCampaignInput** | [**AdCampaignInput**](AdCampaignInput.md)|  | 

### Return type

[**AdCampaign**](AdCampaign.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminCreateAnnouncement**
> MarketingAnnouncement adminCreateAnnouncement(adminCreateAnnouncementRequest)

Prépare l'annonce d'une version (notes contrôlées par les garde-fous) ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final AdminCreateAnnouncementRequest adminCreateAnnouncementRequest = ; // AdminCreateAnnouncementRequest | 

try {
    final response = api.adminCreateAnnouncement(adminCreateAnnouncementRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminCreateAnnouncement: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **adminCreateAnnouncementRequest** | [**AdminCreateAnnouncementRequest**](AdminCreateAnnouncementRequest.md)|  | 

### Return type

[**MarketingAnnouncement**](MarketingAnnouncement.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminCreateMoment**
> MarketingMoment adminCreateMoment(marketingMomentInput)

Ajoute un temps fort (pays vides = tous) ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final MarketingMomentInput marketingMomentInput = ; // MarketingMomentInput | 

try {
    final response = api.adminCreateMoment(marketingMomentInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminCreateMoment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **marketingMomentInput** | [**MarketingMomentInput**](MarketingMomentInput.md)|  | 

### Return type

[**MarketingMoment**](MarketingMoment.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminCreatePartner**
> Partner adminCreatePartner(partnerInput)

Ajoute un prospect (coordonnées professionnelles publiques seulement) ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final PartnerInput partnerInput = ; // PartnerInput | 

try {
    final response = api.adminCreatePartner(partnerInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminCreatePartner: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **partnerInput** | [**PartnerInput**](PartnerInput.md)|  | 

### Return type

[**Partner**](Partner.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminCreateTrackedLink**
> TrackedLink adminCreateTrackedLink(adminCreateTrackedLinkRequest)

Crée un lien suivi (affiche, créateur, campagne) ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final AdminCreateTrackedLinkRequest adminCreateTrackedLinkRequest = ; // AdminCreateTrackedLinkRequest | 

try {
    final response = api.adminCreateTrackedLink(adminCreateTrackedLinkRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminCreateTrackedLink: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **adminCreateTrackedLinkRequest** | [**AdminCreateTrackedLinkRequest**](AdminCreateTrackedLinkRequest.md)|  | 

### Return type

[**TrackedLink**](TrackedLink.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminFreezeCountry**
> adminFreezeCountry(adminFreezeCountryRequest)

Suspend immédiatement tout envoi et toute publication d'un pays ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final AdminFreezeCountryRequest adminFreezeCountryRequest = ; // AdminFreezeCountryRequest | 

try {
    api.adminFreezeCountry(adminFreezeCountryRequest);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminFreezeCountry: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **adminFreezeCountryRequest** | [**AdminFreezeCountryRequest**](AdminFreezeCountryRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminGetMarketingAssetSvg**
> String adminGetMarketingAssetSvg(id)

Aperçu SVG d'un visuel (CSP stricte, sans script)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.adminGetMarketingAssetSvg(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminGetMarketingAssetSvg: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

**String**

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: image/svg+xml, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminGetPartnerDashboard**
> AdminGetPartnerDashboard200Response adminGetPartnerDashboard(id)

Fiche et tableau de bord agrégé d'un partenaire

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.adminGetPartnerDashboard(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminGetPartnerDashboard: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**AdminGetPartnerDashboard200Response**](AdminGetPartnerDashboard200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminLiftCountryFreeze**
> adminLiftCountryFreeze(country)

Lève la suspension d'un pays (décision de l'opérateur) ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String country = country_example; // String | 

try {
    api.adminLiftCountryFreeze(country);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminLiftCountryFreeze: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **country** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListAdCampaigns**
> AdminListAdCampaigns200Response adminListAdCampaigns(page, pageSize)

Campagnes publicitaires (budget, dépense, installations, abonnés attribués)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.adminListAdCampaigns(page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminListAdCampaigns: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]

### Return type

[**AdminListAdCampaigns200Response**](AdminListAdCampaigns200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListAnnouncements**
> AdminListAnnouncements200Response adminListAnnouncements()

Annonces de version

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();

try {
    final response = api.adminListAnnouncements();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminListAnnouncements: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**AdminListAnnouncements200Response**](AdminListAnnouncements200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListCountryFreezes**
> AdminListCountryFreezes200Response adminListCountryFreezes()

Suspensions de pays (crise, deuil national)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();

try {
    final response = api.adminListCountryFreezes();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminListCountryFreezes: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**AdminListCountryFreezes200Response**](AdminListCountryFreezes200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListMarketingAssets**
> AdminListMarketingAssets200Response adminListMarketingAssets(status, page, pageSize)

Pièces du studio (visuels, vidéos), filtrables par état

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final MarketingAssetStatus status = ; // MarketingAssetStatus | 
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.adminListMarketingAssets(status, page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminListMarketingAssets: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | [**MarketingAssetStatus**](.md)|  | [optional] 
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]

### Return type

[**AdminListMarketingAssets200Response**](AdminListMarketingAssets200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListMarketingDecisions**
> AdminListMarketingDecisions200Response adminListMarketingDecisions(outcome, level, page, pageSize)

Journal des décisions du moteur (🟢🟡🟠🔴), filtrable par issue et par niveau

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String outcome = outcome_example; // String | 
final MarketingLevel level = ; // MarketingLevel | 
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.adminListMarketingDecisions(outcome, level, page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminListMarketingDecisions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **outcome** | **String**|  | [optional] 
 **level** | [**MarketingLevel**](.md)|  | [optional] 
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]

### Return type

[**AdminListMarketingDecisions200Response**](AdminListMarketingDecisions200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListMarketingTemplates**
> AdminListMarketingTemplates200Response adminListMarketingTemplates()

Modèles de marque du studio (validés ou non)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();

try {
    final response = api.adminListMarketingTemplates();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminListMarketingTemplates: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**AdminListMarketingTemplates200Response**](AdminListMarketingTemplates200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListMoments**
> AdminListMoments200Response adminListMoments(year)

Temps forts du calendrier (par année)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final int year = 56; // int | 

try {
    final response = api.adminListMoments(year);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminListMoments: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **year** | **int**|  | [optional] 

### Return type

[**AdminListMoments200Response**](AdminListMoments200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListPartners**
> AdminListPartners200Response adminListPartners(stage, kind, country, page, pageSize)

Partenaires et prospects, par score

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final PartnerStage stage = ; // PartnerStage | 
final PartnerKind kind = ; // PartnerKind | 
final String country = country_example; // String | 
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.adminListPartners(stage, kind, country, page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminListPartners: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **stage** | [**PartnerStage**](.md)|  | [optional] 
 **kind** | [**PartnerKind**](.md)|  | [optional] 
 **country** | **String**|  | [optional] 
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]

### Return type

[**AdminListPartners200Response**](AdminListPartners200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListPublications**
> AdminListPublications200Response adminListPublications(status, page, pageSize)

Publications programmées, publiées ou en file manuelle, avec leurs mesures

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String status = status_example; // String | 
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.adminListPublications(status, page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminListPublications: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional] 
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]

### Return type

[**AdminListPublications200Response**](AdminListPublications200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListRetentionCases**
> AdminListRetentionCases200Response adminListRetentionCases(trigger, page, pageSize)

Parcours de rétention (avant de partir, résiliations des stores, alternatives au remboursement)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String trigger = trigger_example; // String | 
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.adminListRetentionCases(trigger, page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminListRetentionCases: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **trigger** | **String**|  | [optional] 
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]

### Return type

[**AdminListRetentionCases200Response**](AdminListRetentionCases200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListTrackedLinks**
> AdminListTrackedLinks200Response adminListTrackedLinks(page, pageSize)

Liens suivis (clics, inscriptions)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.adminListTrackedLinks(page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminListTrackedLinks: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]

### Return type

[**AdminListTrackedLinks200Response**](AdminListTrackedLinks200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminMarketingListening**
> MarketingListening adminMarketingListening()

Écoute des usagers (satisfaction sur 90 jours, rapports mensuels, ambassadeurs, fondateurs)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();

try {
    final response = api.adminMarketingListening();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminMarketingListening: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MarketingListening**](MarketingListening.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminMarketingOverview**
> MarketingOverview adminMarketingOverview()

Vue d'ensemble sur 30 jours (entonnoir, provenances, sollicitations, risque, décisions en attente, rétention)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();

try {
    final response = api.adminMarketingOverview();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminMarketingOverview: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MarketingOverview**](MarketingOverview.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminProduceMarketingAsset**
> MarketingAsset adminProduceMarketingAsset(marketingAssetInput)

Produit une pièce hors série à partir d'un modèle (contrôlée ; 🟠 puis 🔴 après deux refus) ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final MarketingAssetInput marketingAssetInput = ; // MarketingAssetInput | 

try {
    final response = api.adminProduceMarketingAsset(marketingAssetInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminProduceMarketingAsset: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **marketingAssetInput** | [**MarketingAssetInput**](MarketingAssetInput.md)|  | 

### Return type

[**MarketingAsset**](MarketingAsset.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminPublicationAction**
> MarketingPublication adminPublicationAction(id, adminPublicationActionRequest)

Marque publiée à la main, saisit les vues, ou annule ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AdminPublicationActionRequest adminPublicationActionRequest = ; // AdminPublicationActionRequest | 

try {
    final response = api.adminPublicationAction(id, adminPublicationActionRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminPublicationAction: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **adminPublicationActionRequest** | [**AdminPublicationActionRequest**](AdminPublicationActionRequest.md)|  | 

### Return type

[**MarketingPublication**](MarketingPublication.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminResolveMarketingDecision**
> MarketingDecision adminResolveMarketingDecision(id, adminResolveMarketingDecisionRequest)

L'opérateur approuve (l'action est exécutée) ou refuse une décision critique ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AdminResolveMarketingDecisionRequest adminResolveMarketingDecisionRequest = ; // AdminResolveMarketingDecisionRequest | 

try {
    final response = api.adminResolveMarketingDecision(id, adminResolveMarketingDecisionRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminResolveMarketingDecision: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **adminResolveMarketingDecisionRequest** | [**AdminResolveMarketingDecisionRequest**](AdminResolveMarketingDecisionRequest.md)|  | 

### Return type

[**MarketingDecision**](MarketingDecision.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminReviseMarketingAsset**
> MarketingAsset adminReviseMarketingAsset(id, adminReviseMarketingAssetRequest)

Nouvelle version des textes d'une pièce, recontrôlée ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AdminReviseMarketingAssetRequest adminReviseMarketingAssetRequest = ; // AdminReviseMarketingAssetRequest | 

try {
    final response = api.adminReviseMarketingAsset(id, adminReviseMarketingAssetRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminReviseMarketingAsset: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **adminReviseMarketingAssetRequest** | [**AdminReviseMarketingAssetRequest**](AdminReviseMarketingAssetRequest.md)|  | 

### Return type

[**MarketingAsset**](MarketingAsset.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminSchedulePublication**
> MarketingPublication adminSchedulePublication(marketingPublicationInput)

Programme une pièce approuvée sur un canal (lien suivi créé, variante A ou B) ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final MarketingPublicationInput marketingPublicationInput = ; // MarketingPublicationInput | 

try {
    final response = api.adminSchedulePublication(marketingPublicationInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminSchedulePublication: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **marketingPublicationInput** | [**MarketingPublicationInput**](MarketingPublicationInput.md)|  | 

### Return type

[**MarketingPublication**](MarketingPublication.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminSeedMoments**
> AdminSeedMoments200Response adminSeedMoments(adminSeedMomentsRequest)

Pose les temps forts d'une année (dates fixes, lunaires indicatives, Black Friday) sans rien écraser

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final AdminSeedMomentsRequest adminSeedMomentsRequest = ; // AdminSeedMomentsRequest | 

try {
    final response = api.adminSeedMoments(adminSeedMomentsRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminSeedMoments: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **adminSeedMomentsRequest** | [**AdminSeedMomentsRequest**](AdminSeedMomentsRequest.md)|  | 

### Return type

[**AdminSeedMoments200Response**](AdminSeedMoments200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminSendAnnouncement**
> AdminSendBetaRelease200Response adminSendAnnouncement(id)

Envoie « Nouveau dans Omeo » aux usagers des pays concernés (une fois) ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.adminSendAnnouncement(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminSendAnnouncement: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**AdminSendBetaRelease200Response**](AdminSendBetaRelease200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminUpdateMoment**
> MarketingMoment adminUpdateMoment(id, marketingMomentPatch)

Corrige un temps fort (une date corrigée n'est plus lunaire) ou le suspend ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final MarketingMomentPatch marketingMomentPatch = ; // MarketingMomentPatch | 

try {
    final response = api.adminUpdateMoment(id, marketingMomentPatch);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminUpdateMoment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **marketingMomentPatch** | [**MarketingMomentPatch**](MarketingMomentPatch.md)|  | 

### Return type

[**MarketingMoment**](MarketingMoment.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminUpdatePartner**
> Partner adminUpdatePartner(id, partnerPatch)

Met à jour un partenaire ; passer à `agreed` ouvre une décision de l'opérateur ; journalisé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminMarketingApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final PartnerPatch partnerPatch = ; // PartnerPatch | 

try {
    final response = api.adminUpdatePartner(id, partnerPatch);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminMarketingApi->adminUpdatePartner: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **partnerPatch** | [**PartnerPatch**](PartnerPatch.md)|  | 

### Return type

[**Partner**](Partner.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


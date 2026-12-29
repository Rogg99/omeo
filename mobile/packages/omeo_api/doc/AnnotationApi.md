# omeo_api.api.AnnotationApi

## Load the API package
```dart
import 'package:omeo_api/api.dart';
```

All URIs are relative to *http://api.localhost/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**acceptAnnotatorInvitation**](AnnotationApi.md#acceptannotatorinvitation) | **POST** /annotation/invitations/accept | Devient annotateur avec un code d&#39;invitation (usage unique, rattaché à un pays)
[**createAnnotationFieldPhoto**](AnnotationApi.md#createannotationfieldphoto) | **POST** /annotation/field-photos | Photo de terrain d&#39;un annotateur, avec le plat qu&#39;il mange (F7)
[**decideAnnotationArbitration**](AnnotationApi.md#decideannotationarbitration) | **POST** /annotation/arbitration/{id}/decision | Décision d&#39;un validateur sur une analyse en désaccord
[**getAnnotationDish**](AnnotationApi.md#getannotationdish) | **GET** /annotation/dishes/{key} | Détail d&#39;un plat sur la période (F3) - galerie, répartition des avis, règles actives
[**getAnnotationQueue**](AnnotationApi.md#getannotationqueue) | **GET** /annotation/queue | Prochaines cartes de la file (F4, F9) dans le pays de l&#39;annotateur
[**getAnnotator**](AnnotationApi.md#getannotator) | **GET** /annotation/me | Profil d&#39;annotateur du compte connecté (pays, statut, fiabilité)
[**getAnnotatorPayoutMethod**](AnnotationApi.md#getannotatorpayoutmethod) | **GET** /annotation/me/payout-method | Profil de paiement mobile money (F15)
[**getAnnotatorPayroll**](AnnotationApi.md#getannotatorpayroll) | **GET** /annotation/me/payroll | Gain de la semaine en cours, cumul sous le minimum et relevés (F15)
[**getAnnotatorStats**](AnnotationApi.md#getannotatorstats) | **GET** /annotation/me/stats | Motivation de l&#39;annotateur (F11), objectif du jour, série, plats maîtrisés, règles, classement
[**listAnnotationArbitration**](AnnotationApi.md#listannotationarbitration) | **GET** /annotation/arbitration | Analyses en désaccord du pays, à trancher par un validateur (F8)
[**listAnnotationDishCandidates**](AnnotationApi.md#listannotationdishcandidates) | **GET** /annotation/dishes/{key}/candidates | Plats proches pour corriger une prédiction (F5, étapes 2 et 3), sans texte libre
[**listAnnotationDishes**](AnnotationApi.md#listannotationdishes) | **GET** /annotation/dishes | Plats ayant reçu des avis d&#39;annotateurs sur la période (F1, F2), dans le pays de l&#39;annotateur
[**listAnnotationFoods**](AnnotationApi.md#listannotationfoods) | **GET** /annotation/analyses/{id}/foods | Aliments fréquents du plat de la carte, pour ajouter un ingrédient (F6)
[**listAnnotatorWarnings**](AnnotationApi.md#listannotatorwarnings) | **GET** /annotation/me/warnings | Avertissements reçus (F14), du plus récent au plus ancien, 20 au plus
[**markAnnotatorWarningsRead**](AnnotationApi.md#markannotatorwarningsread) | **POST** /annotation/me/warnings/read | Marque tous les avertissements comme lus
[**putAnnotationReview**](AnnotationApi.md#putannotationreview) | **PUT** /annotation/analyses/{id}/review | Avis d&#39;un annotateur sur une analyse (remplace son avis précédent)
[**resendAnnotatorPayoutCode**](AnnotationApi.md#resendannotatorpayoutcode) | **POST** /annotation/me/payout-method/resend | Renvoie un code SMS au numéro en attente
[**setAnnotatorPayoutMethod**](AnnotationApi.md#setannotatorpayoutmethod) | **PUT** /annotation/me/payout-method | Enregistre le profil ; un nouveau numéro ou opérateur reçoit un code SMS
[**verifyAnnotatorPayoutMethod**](AnnotationApi.md#verifyannotatorpayoutmethod) | **POST** /annotation/me/payout-method/verify | Valide le numéro avec le code SMS (6 chiffres, 10 minutes, 5 essais)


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

# **createAnnotationFieldPhoto**
> AnnotationFieldPhoto createAnnotationFieldPhoto(annotationFieldPhotoInput)

Photo de terrain d'un annotateur, avec le plat qu'il mange (F7)

`upload_id` vient de POST /me/uploads (`meal_photo`). Le scan est fait hors quota ; une fois fini, l'analyse entre dans la file et le plat de l'auteur compte comme son avis. 409 `photo_consent_required` sans le consentement `photo_training`, 409 `field_photo_limit` au-delà de la limite quotidienne, 400 `dish_key.invalid` pour un plat inconnu du pays. 

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final AnnotationFieldPhotoInput annotationFieldPhotoInput = ; // AnnotationFieldPhotoInput | 

try {
    final response = api.createAnnotationFieldPhoto(annotationFieldPhotoInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->createAnnotationFieldPhoto: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **annotationFieldPhotoInput** | [**AnnotationFieldPhotoInput**](AnnotationFieldPhotoInput.md)|  | 

### Return type

[**AnnotationFieldPhoto**](AnnotationFieldPhoto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **decideAnnotationArbitration**
> AnnotationDecision decideAnnotationArbitration(id, annotationDecisionInput)

Décision d'un validateur sur une analyse en désaccord

`dish` exige `dish_key`, qui doit être le plat de l'IA ou l'un des plats votés (400 `dish_key.invalid`). Une correction approuvée crée sa règle tout de suite, les autres corrections sont rejetées ; les avis sont jugés et l'analyse devient photo de contrôle. 404 si l'analyse n'est plus à trancher. Journalisé. 

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AnnotationDecisionInput annotationDecisionInput = ; // AnnotationDecisionInput | 

try {
    final response = api.decideAnnotationArbitration(id, annotationDecisionInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->decideAnnotationArbitration: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **annotationDecisionInput** | [**AnnotationDecisionInput**](AnnotationDecisionInput.md)|  | 

### Return type

[**AnnotationDecision**](AnnotationDecision.md)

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

Profil d'annotateur du compte connecté (pays, statut, fiabilité)

Renvoyé aussi pour un compte suspendu (`status: suspended`), pour que l'app affiche l'écran de suspension ; les autres opérations lui répondent 403 `not_annotator`. 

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

# **getAnnotatorPayoutMethod**
> AnnotatorPayoutMethod getAnnotatorPayoutMethod()

Profil de paiement mobile money (F15)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();

try {
    final response = api.getAnnotatorPayoutMethod();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->getAnnotatorPayoutMethod: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**AnnotatorPayoutMethod**](AnnotatorPayoutMethod.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAnnotatorPayroll**
> AnnotatorPayroll getAnnotatorPayroll()

Gain de la semaine en cours, cumul sous le minimum et relevés (F15)

0,02 USD par retour correct, semaine du lundi au dimanche dans le fuseau du compte. Montants en centimes.

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();

try {
    final response = api.getAnnotatorPayroll();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->getAnnotatorPayroll: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**AnnotatorPayroll**](AnnotatorPayroll.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAnnotatorStats**
> AnnotatorStats getAnnotatorStats(tz)

Motivation de l'annotateur (F11), objectif du jour, série, plats maîtrisés, règles, classement

Jours et semaine (du lundi) dans le fuseau `tz` du téléphone. Le classement ne montre que prénom et initiale.

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final String tz = tz_example; // String | Fuseau IANA

try {
    final response = api.getAnnotatorStats(tz);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->getAnnotatorStats: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **tz** | **String**| Fuseau IANA | [optional] [default to 'UTC']

### Return type

[**AnnotatorStats**](AnnotatorStats.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listAnnotationArbitration**
> AnnotationArbitrationList listAnnotationArbitration(dish)

Analyses en désaccord du pays, à trancher par un validateur (F8)

403 `not_validator` si l'annotateur n'est pas validateur. 50 analyses au plus, les plus anciennes d'abord.

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final String dish = dish_example; // String | 

try {
    final response = api.listAnnotationArbitration(dish);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->listAnnotationArbitration: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **dish** | **String**|  | [optional] 

### Return type

[**AnnotationArbitrationList**](AnnotationArbitrationList.md)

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

# **listAnnotationFoods**
> AnnotationFoods listAnnotationFoods(id)

Aliments fréquents du plat de la carte, pour ajouter un ingrédient (F6)

24 au plus, aliments publiés seulement. 404 si la carte n'est plus notable par l'annotateur.

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.listAnnotationFoods(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->listAnnotationFoods: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**AnnotationFoods**](AnnotationFoods.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listAnnotatorWarnings**
> AnnotatorWarnings listAnnotatorWarnings()

Avertissements reçus (F14), du plus récent au plus ancien, 20 au plus

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();

try {
    final response = api.listAnnotatorWarnings();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->listAnnotatorWarnings: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**AnnotatorWarnings**](AnnotatorWarnings.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **markAnnotatorWarningsRead**
> markAnnotatorWarningsRead()

Marque tous les avertissements comme lus

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();

try {
    api.markAnnotatorWarningsRead();
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->markAnnotatorWarningsRead: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putAnnotationReview**
> AnnotationReview putAnnotationReview(id, annotationReviewInput)

Avis d'un annotateur sur une analyse (remplace son avis précédent)

`wrong_dish` exige `corrected_dish_key`, choisi parmi les alternatives de la carte ou les plats proposés (400 `corrected_dish_key.invalid` sinon) ; `unusable` exige `unusable_reason`. 404 si l'analyse n'est plus dans la file de l'annotateur. 60 avis par minute. Sur une photo de contrôle, `control` donne parfois (toujours en remise à niveau) le retour immédiat ; il est null sinon, et rien ne distingue une carte de contrôle. 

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

# **resendAnnotatorPayoutCode**
> AnnotatorPayoutMethod resendAnnotatorPayoutCode()

Renvoie un code SMS au numéro en attente

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();

try {
    final response = api.resendAnnotatorPayoutCode();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->resendAnnotatorPayoutCode: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**AnnotatorPayoutMethod**](AnnotatorPayoutMethod.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setAnnotatorPayoutMethod**
> AnnotatorPayoutMethod setAnnotatorPayoutMethod(annotatorPayoutMethodInput)

Enregistre le profil ; un nouveau numéro ou opérateur reçoit un code SMS

Données chiffrées au repos, jamais journalisées. 503 sms_unavailable sans fournisseur SMS ; 429 too_many_codes au-delà de 5 codes par jour.

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final AnnotatorPayoutMethodInput annotatorPayoutMethodInput = ; // AnnotatorPayoutMethodInput | 

try {
    final response = api.setAnnotatorPayoutMethod(annotatorPayoutMethodInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->setAnnotatorPayoutMethod: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **annotatorPayoutMethodInput** | [**AnnotatorPayoutMethodInput**](AnnotatorPayoutMethodInput.md)|  | 

### Return type

[**AnnotatorPayoutMethod**](AnnotatorPayoutMethod.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verifyAnnotatorPayoutMethod**
> AnnotatorPayoutMethod verifyAnnotatorPayoutMethod(annotatorPayoutCode)

Valide le numéro avec le code SMS (6 chiffres, 10 minutes, 5 essais)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAnnotationApi();
final AnnotatorPayoutCode annotatorPayoutCode = ; // AnnotatorPayoutCode | 

try {
    final response = api.verifyAnnotatorPayoutMethod(annotatorPayoutCode);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AnnotationApi->verifyAnnotatorPayoutMethod: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **annotatorPayoutCode** | [**AnnotatorPayoutCode**](AnnotatorPayoutCode.md)|  | 

### Return type

[**AnnotatorPayoutMethod**](AnnotatorPayoutMethod.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


# omeo_api.api.BetaApi

## Load the API package
```dart
import 'package:omeo_api/api.dart';
```

All URIs are relative to *http://api.localhost/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**confirmBetaSignup**](BetaApi.md#confirmbetasignup) | **POST** /beta/testers/confirm | Confirme l&#39;adresse du testeur (lien de l&#39;email, valable 7 jours)
[**createBetaSignup**](BetaApi.md#createbetasignup) | **POST** /beta/testers | Inscription d&#39;un visiteur comme testeur (captcha) ; envoie l&#39;email de confirmation
[**unsubscribeBeta**](BetaApi.md#unsubscribebeta) | **POST** /beta/testers/unsubscribe | Désinscription du programme bêta (lien des emails)


# **confirmBetaSignup**
> ConfirmBetaSignup200Response confirmBetaSignup(betaToken)

Confirme l'adresse du testeur (lien de l'email, valable 7 jours)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBetaApi();
final BetaToken betaToken = ; // BetaToken | 

try {
    final response = api.confirmBetaSignup(betaToken);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BetaApi->confirmBetaSignup: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **betaToken** | [**BetaToken**](BetaToken.md)|  | 

### Return type

[**ConfirmBetaSignup200Response**](ConfirmBetaSignup200Response.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createBetaSignup**
> createBetaSignup(betaSignupInput)

Inscription d'un visiteur comme testeur (captcha) ; envoie l'email de confirmation

Réponse identique que l'adresse soit nouvelle ou déjà inscrite (aucune énumération).

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBetaApi();
final BetaSignupInput betaSignupInput = ; // BetaSignupInput | 

try {
    api.createBetaSignup(betaSignupInput);
} on DioException catch (e) {
    print('Exception when calling BetaApi->createBetaSignup: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **betaSignupInput** | [**BetaSignupInput**](BetaSignupInput.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unsubscribeBeta**
> unsubscribeBeta(betaToken)

Désinscription du programme bêta (lien des emails)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getBetaApi();
final BetaToken betaToken = ; // BetaToken | 

try {
    api.unsubscribeBeta(betaToken);
} on DioException catch (e) {
    print('Exception when calling BetaApi->unsubscribeBeta: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **betaToken** | [**BetaToken**](BetaToken.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


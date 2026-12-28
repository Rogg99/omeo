# omeo_api.api.AdminBetaApi

## Load the API package
```dart
import 'package:omeo_api/api.dart';
```

All URIs are relative to *http://api.localhost/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**adminDecideBetaTester**](AdminBetaApi.md#admindecidebetatester) | **POST** /admin/beta-testers/{id}/decision | Valide (email avec le lien de la dernière version) ou refuse un testeur confirmé
[**adminListBetaTesters**](AdminBetaApi.md#adminlistbetatesters) | **GET** /admin/beta-testers | Testeurs bêta inscrits
[**adminSendBetaRelease**](AdminBetaApi.md#adminsendbetarelease) | **POST** /admin/beta/release | Envoie la version bêta courante (réglages beta.*) aux testeurs validés qui ne l&#39;ont pas reçue


# **adminDecideBetaTester**
> BetaTester adminDecideBetaTester(id, adminDecideBetaTesterRequest)

Valide (email avec le lien de la dernière version) ou refuse un testeur confirmé

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminBetaApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AdminDecideBetaTesterRequest adminDecideBetaTesterRequest = ; // AdminDecideBetaTesterRequest | 

try {
    final response = api.adminDecideBetaTester(id, adminDecideBetaTesterRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminBetaApi->adminDecideBetaTester: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **adminDecideBetaTesterRequest** | [**AdminDecideBetaTesterRequest**](AdminDecideBetaTesterRequest.md)|  | 

### Return type

[**BetaTester**](BetaTester.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListBetaTesters**
> AdminListBetaTesters200Response adminListBetaTesters(status, platform, q, page, pageSize)

Testeurs bêta inscrits

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminBetaApi();
final BetaStatus status = ; // BetaStatus | 
final String platform = platform_example; // String | 
final String q = q_example; // String | 
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.adminListBetaTesters(status, platform, q, page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminBetaApi->adminListBetaTesters: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | [**BetaStatus**](.md)|  | [optional] 
 **platform** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]

### Return type

[**AdminListBetaTesters200Response**](AdminListBetaTesters200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminSendBetaRelease**
> AdminSendBetaRelease200Response adminSendBetaRelease()

Envoie la version bêta courante (réglages beta.*) aux testeurs validés qui ne l'ont pas reçue

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminBetaApi();

try {
    final response = api.adminSendBetaRelease();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminBetaApi->adminSendBetaRelease: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**AdminSendBetaRelease200Response**](AdminSendBetaRelease200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


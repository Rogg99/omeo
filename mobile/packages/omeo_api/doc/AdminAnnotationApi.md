# omeo_api.api.AdminAnnotationApi

## Load the API package
```dart
import 'package:omeo_api/api.dart';
```

All URIs are relative to *http://api.localhost/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**adminCreateAnnotatorInvitation**](AdminAnnotationApi.md#admincreateannotatorinvitation) | **POST** /admin/annotation/invitations | Crée une invitation d&#39;annotateur pour un pays ; le code n&#39;est montré qu&#39;ici (journalisé)
[**adminListAnnotatorInvitations**](AdminAnnotationApi.md#adminlistannotatorinvitations) | **GET** /admin/annotation/invitations | Invitations d&#39;annotateurs (les codes ne sont jamais renvoyés)
[**adminRevokeAnnotatorInvitation**](AdminAnnotationApi.md#adminrevokeannotatorinvitation) | **DELETE** /admin/annotation/invitations/{id} | Révoque une invitation non utilisée (journalisé) ; 409 &#x60;invitation_used&#x60; si déjà acceptée


# **adminCreateAnnotatorInvitation**
> AdminCreateAnnotatorInvitation201Response adminCreateAnnotatorInvitation(adminCreateAnnotatorInvitationRequest)

Crée une invitation d'annotateur pour un pays ; le code n'est montré qu'ici (journalisé)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final AdminCreateAnnotatorInvitationRequest adminCreateAnnotatorInvitationRequest = ; // AdminCreateAnnotatorInvitationRequest | 

try {
    final response = api.adminCreateAnnotatorInvitation(adminCreateAnnotatorInvitationRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminCreateAnnotatorInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **adminCreateAnnotatorInvitationRequest** | [**AdminCreateAnnotatorInvitationRequest**](AdminCreateAnnotatorInvitationRequest.md)|  | 

### Return type

[**AdminCreateAnnotatorInvitation201Response**](AdminCreateAnnotatorInvitation201Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListAnnotatorInvitations**
> AdminListAnnotatorInvitations200Response adminListAnnotatorInvitations(page, pageSize)

Invitations d'annotateurs (les codes ne sont jamais renvoyés)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.adminListAnnotatorInvitations(page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminListAnnotatorInvitations: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]

### Return type

[**AdminListAnnotatorInvitations200Response**](AdminListAnnotatorInvitations200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminRevokeAnnotatorInvitation**
> adminRevokeAnnotatorInvitation(id)

Révoque une invitation non utilisée (journalisé) ; 409 `invitation_used` si déjà acceptée

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.adminRevokeAnnotatorInvitation(id);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminRevokeAnnotatorInvitation: $e\n');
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


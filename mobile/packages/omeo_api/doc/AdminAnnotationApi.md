# omeo_api.api.AdminAnnotationApi

## Load the API package
```dart
import 'package:omeo_api/api.dart';
```

All URIs are relative to *http://api.localhost/api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**adminCancelPayrollPaid**](AdminAnnotationApi.md#admincancelpayrollpaid) | **POST** /admin/annotation/payroll/{id}/cancel-paid | Annule un enregistrement de paiement (motif obligatoire) ; l&#39;ancien enregistrement et sa preuve restent
[**adminCreateAnnotatorAdjustment**](AdminAnnotationApi.md#admincreateannotatoradjustment) | **POST** /admin/annotation/annotators/{id}/adjustments | Régularisation (négative pour un avis frauduleux), appliquée au prochain relevé (journalisé)
[**adminCreateAnnotatorInvitation**](AdminAnnotationApi.md#admincreateannotatorinvitation) | **POST** /admin/annotation/invitations | Crée une invitation d&#39;annotateur pour un pays ; le code n&#39;est montré qu&#39;ici (journalisé)
[**adminCreatePaymentProofUpload**](AdminAnnotationApi.md#admincreatepaymentproofupload) | **POST** /admin/annotation/payroll/proof-uploads | Ticket d&#39;envoi présigné de la preuve de paiement (JPEG, PNG ou WebP, 5 Mo au plus, bucket privé)
[**adminGetAnnotator**](AdminAnnotationApi.md#admingetannotator) | **GET** /admin/annotation/annotators/{id} | Fiche d&#39;un annotateur (courbe, répartition, contrôles, plats ratés, temps médian, avertissements, paie)
[**adminGetPayrollProof**](AdminAnnotationApi.md#admingetpayrollproof) | **GET** /admin/annotation/payroll/{id}/proof | URL signée (2 minutes) de la preuve de paiement (consultation journalisée)
[**adminListAnnotatorInvitations**](AdminAnnotationApi.md#adminlistannotatorinvitations) | **GET** /admin/annotation/invitations | Invitations d&#39;annotateurs (les codes ne sont jamais renvoyés)
[**adminListAnnotatorPayroll**](AdminAnnotationApi.md#adminlistannotatorpayroll) | **GET** /admin/annotation/payroll | Relevés d&#39;une semaine (par défaut la dernière close), numéros masqués ; aucune action de paiement
[**adminListAnnotators**](AdminAnnotationApi.md#adminlistannotators) | **GET** /admin/annotation/annotators | Annotateurs (F16), palier, score, tendance sur 7 jours, avis et gain de la semaine
[**adminMarkPayrollPaid**](AdminAnnotationApi.md#adminmarkpayrollpaid) | **POST** /admin/annotation/payroll/{id}/mark-paid | Enregistre un paiement fait hors Omeo (référence unique, date, preuve) ; jamais un transfert
[**adminResendPayrollReport**](AdminAnnotationApi.md#adminresendpayrollreport) | **POST** /admin/annotation/payroll/report | Renvoie le rapport de paie Telegram d&#39;une semaine (journalisé)
[**adminRevokeAnnotatorInvitation**](AdminAnnotationApi.md#adminrevokeannotatorinvitation) | **DELETE** /admin/annotation/invitations/{id} | Révoque une invitation non utilisée (journalisé) ; 409 &#x60;invitation_used&#x60; si déjà acceptée
[**adminSetAnnotatorStatus**](AdminAnnotationApi.md#adminsetannotatorstatus) | **POST** /admin/annotation/annotators/{id}/status | Remise à niveau, suspension, réactivation, nomination ou retrait de validateur (motif obligatoire, journalisé)


# **adminCancelPayrollPaid**
> AdminPayrollRow adminCancelPayrollPaid(id, adminCancelPayrollPaidRequest)

Annule un enregistrement de paiement (motif obligatoire) ; l'ancien enregistrement et sa preuve restent

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AdminCancelPayrollPaidRequest adminCancelPayrollPaidRequest = ; // AdminCancelPayrollPaidRequest | 

try {
    final response = api.adminCancelPayrollPaid(id, adminCancelPayrollPaidRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminCancelPayrollPaid: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **adminCancelPayrollPaidRequest** | [**AdminCancelPayrollPaidRequest**](AdminCancelPayrollPaidRequest.md)|  | 

### Return type

[**AdminPayrollRow**](AdminPayrollRow.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminCreateAnnotatorAdjustment**
> AdminAnnotatorDetail adminCreateAnnotatorAdjustment(id, adminAnnotatorAdjustmentInput)

Régularisation (négative pour un avis frauduleux), appliquée au prochain relevé (journalisé)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AdminAnnotatorAdjustmentInput adminAnnotatorAdjustmentInput = ; // AdminAnnotatorAdjustmentInput | 

try {
    final response = api.adminCreateAnnotatorAdjustment(id, adminAnnotatorAdjustmentInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminCreateAnnotatorAdjustment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **adminAnnotatorAdjustmentInput** | [**AdminAnnotatorAdjustmentInput**](AdminAnnotatorAdjustmentInput.md)|  | 

### Return type

[**AdminAnnotatorDetail**](AdminAnnotatorDetail.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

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

# **adminCreatePaymentProofUpload**
> UploadTicket adminCreatePaymentProofUpload(adminCreatePaymentProofUploadRequest)

Ticket d'envoi présigné de la preuve de paiement (JPEG, PNG ou WebP, 5 Mo au plus, bucket privé)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final AdminCreatePaymentProofUploadRequest adminCreatePaymentProofUploadRequest = ; // AdminCreatePaymentProofUploadRequest | 

try {
    final response = api.adminCreatePaymentProofUpload(adminCreatePaymentProofUploadRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminCreatePaymentProofUpload: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **adminCreatePaymentProofUploadRequest** | [**AdminCreatePaymentProofUploadRequest**](AdminCreatePaymentProofUploadRequest.md)|  | 

### Return type

[**UploadTicket**](UploadTicket.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminGetAnnotator**
> AdminAnnotatorDetail adminGetAnnotator(id)

Fiche d'un annotateur (courbe, répartition, contrôles, plats ratés, temps médian, avertissements, paie)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.adminGetAnnotator(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminGetAnnotator: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**AdminAnnotatorDetail**](AdminAnnotatorDetail.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminGetPayrollProof**
> AdminGetPayrollProof200Response adminGetPayrollProof(id)

URL signée (2 minutes) de la preuve de paiement (consultation journalisée)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.adminGetPayrollProof(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminGetPayrollProof: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**AdminGetPayrollProof200Response**](AdminGetPayrollProof200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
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

# **adminListAnnotatorPayroll**
> AdminListAnnotatorPayroll200Response adminListAnnotatorPayroll(page, pageSize, week, status)

Relevés d'une semaine (par défaut la dernière close), numéros masqués ; aucune action de paiement

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final int page = 56; // int | 
final int pageSize = 56; // int | 
final DateTime week = 2013-10-20; // DateTime | Un jour de la semaine voulue (ramené au lundi)
final PayrollStatementStatus status = ; // PayrollStatementStatus | 

try {
    final response = api.adminListAnnotatorPayroll(page, pageSize, week, status);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminListAnnotatorPayroll: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]
 **week** | **DateTime**| Un jour de la semaine voulue (ramené au lundi) | [optional] 
 **status** | [**PayrollStatementStatus**](.md)|  | [optional] 

### Return type

[**AdminListAnnotatorPayroll200Response**](AdminListAnnotatorPayroll200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminListAnnotators**
> AdminListAnnotators200Response adminListAnnotators(page, pageSize, country, tier, status, q, ordering)

Annotateurs (F16), palier, score, tendance sur 7 jours, avis et gain de la semaine

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final int page = 56; // int | 
final int pageSize = 56; // int | 
final String country = country_example; // String | 
final AnnotatorTier tier = ; // AnnotatorTier | 
final String status = status_example; // String | 
final String q = q_example; // String | Email, prénom ou nom
final String ordering = ordering_example; // String | 

try {
    final response = api.adminListAnnotators(page, pageSize, country, tier, status, q, ordering);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminListAnnotators: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]
 **country** | **String**|  | [optional] 
 **tier** | [**AnnotatorTier**](.md)|  | [optional] 
 **status** | **String**|  | [optional] 
 **q** | **String**| Email, prénom ou nom | [optional] 
 **ordering** | **String**|  | [optional] [default to 'score']

### Return type

[**AdminListAnnotators200Response**](AdminListAnnotators200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminMarkPayrollPaid**
> AdminPayrollRow adminMarkPayrollPaid(id, adminMarkPaidInput)

Enregistre un paiement fait hors Omeo (référence unique, date, preuve) ; jamais un transfert

Preuve vérifiée (type réel), ré-encodée sans métadonnées, stockée en privé. Montant du relevé non modifiable. 409 `statement_not_payable` ou `payment_reference_used`.

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AdminMarkPaidInput adminMarkPaidInput = ; // AdminMarkPaidInput | 

try {
    final response = api.adminMarkPayrollPaid(id, adminMarkPaidInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminMarkPayrollPaid: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **adminMarkPaidInput** | [**AdminMarkPaidInput**](AdminMarkPaidInput.md)|  | 

### Return type

[**AdminPayrollRow**](AdminPayrollRow.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminResendPayrollReport**
> AdminResendPayrollReport200Response adminResendPayrollReport(adminResendPayrollReportRequest)

Renvoie le rapport de paie Telegram d'une semaine (journalisé)

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final AdminResendPayrollReportRequest adminResendPayrollReportRequest = ; // AdminResendPayrollReportRequest | 

try {
    final response = api.adminResendPayrollReport(adminResendPayrollReportRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminResendPayrollReport: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **adminResendPayrollReportRequest** | [**AdminResendPayrollReportRequest**](AdminResendPayrollReportRequest.md)|  | 

### Return type

[**AdminResendPayrollReport200Response**](AdminResendPayrollReport200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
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

# **adminSetAnnotatorStatus**
> AdminAnnotatorDetail adminSetAnnotatorStatus(id, adminAnnotatorStatusInput)

Remise à niveau, suspension, réactivation, nomination ou retrait de validateur (motif obligatoire, journalisé)

409 `annotator_suspended` (remise à niveau d'un compte suspendu) ou `annotator_active` (réactivation d'un compte actif).

### Example
```dart
import 'package:omeo_api/api.dart';

final api = OmeoApi().getAdminAnnotationApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AdminAnnotatorStatusInput adminAnnotatorStatusInput = ; // AdminAnnotatorStatusInput | 

try {
    final response = api.adminSetAnnotatorStatus(id, adminAnnotatorStatusInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminAnnotationApi->adminSetAnnotatorStatus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **adminAnnotatorStatusInput** | [**AdminAnnotatorStatusInput**](AdminAnnotatorStatusInput.md)|  | 

### Return type

[**AdminAnnotatorDetail**](AdminAnnotatorDetail.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


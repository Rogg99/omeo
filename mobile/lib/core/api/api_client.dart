import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:omeo/core/api/global_errors.dart';
import 'package:omeo/core/api/interceptors.dart';
import 'package:omeo/core/api/tls_roots.dart';
import 'package:omeo/core/api/token_store.dart';
import 'package:omeo_api/omeo_api.dart';

/// Paramètres de construction du client HTTP.
typedef ApiClientOptions = ({
  String baseUrl,
  String clientId,
  String Function() languageTag,
  String Function() timezone,

  /// Épinglage TLS sur les autorités racines de l'API (staging, prod).
  bool pinTls,
});

/// Construit le client généré avec les intercepteurs de l'app.
OmeoApi buildApiClient({
  required ApiClientOptions options,
  required TokenStore tokens,
  required GlobalErrorBus errors,
}) {
  BaseOptions base() => BaseOptions(
    baseUrl: options.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
    sendTimeout: const Duration(seconds: 20),
    contentType: Headers.jsonContentType,
  );

  final headers = ClientHeadersInterceptor(
    languageTag: options.languageTag,
    timezone: options.timezone,
    clientId: options.clientId,
  );

  // Client séparé pour le renouvellement : il ne passe pas par
  // l'intercepteur d'authentification (pas d'attente circulaire).
  final refreshDio = Dio(base())..interceptors.add(headers);
  final dio = Dio(base());
  if (options.pinTls) {
    _pin(refreshDio);
    _pin(dio);
  }

  final refreshApi = AuthApi(refreshDio);
  dio.interceptors.addAll([
    headers,
    AuthInterceptor(
      dio: dio,
      tokens: tokens,
      errors: errors,
      refresh: (refreshToken) async {
        final response = await refreshApi.refreshToken(
          refreshTokenRequest: RefreshTokenRequest(refresh: refreshToken),
        );
        final t = response.data!;
        return (access: t.access, refresh: t.refresh);
      },
    ),
    GlobalErrorInterceptor(errors),
  ]);
  return OmeoApi(dio: dio);
}

/// Épinglage TLS : seules les autorités racines de [apiTrustedRootsPem] sont
/// reconnues, à la place du magasin du système. La validation de la chaîne
/// et du nom d'hôte reste celle du système.
void _pin(Dio dio) {
  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () {
      final context = SecurityContext()
        ..setTrustedCertificatesBytes(utf8.encode(apiTrustedRootsPem));
      return HttpClient(context: context)
        ..findProxy = HttpClient.findProxyFromEnvironment;
    },
  );
}

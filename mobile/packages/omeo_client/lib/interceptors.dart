import 'dart:async';

import 'package:dio/dio.dart';
import 'package:omeo_client/api_failure.dart';
import 'package:omeo_client/global_errors.dart';
import 'package:omeo_client/token_store.dart';

/// En-têtes communs (conventions-api.md) : langue, fuseau et client.
class ClientHeadersInterceptor extends Interceptor {
  ClientHeadersInterceptor({
    required this.languageTag,
    required this.timezone,
    required this.clientId,
  });

  /// Lus à chaque requête : la langue et le fuseau peuvent changer.
  final String Function() languageTag;
  final String Function() timezone;

  /// Ex. `mobile/1.4.0 (android 15)`.
  final String clientId;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.addAll({
      'Accept-Language': languageTag(),
      'X-Timezone': timezone(),
      'X-Client': clientId,
    });
    handler.next(options);
  }
}

/// Renouvelle le jeton d'accès.
typedef RefreshCall = Future<SessionTokens> Function(String refreshToken);

/// Authentification : ajoute le jeton, et sur 401 token_expired renouvelle
/// la session une seule fois pour toutes les requêtes en attente, puis les
/// rejoue. Sur 401 not_authenticated ou refresh refusé : déconnexion.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this.dio,
    required this.tokens,
    required this.refresh,
    required this.errors,
  });

  final Dio dio;
  final TokenStore tokens;
  final RefreshCall refresh;
  final GlobalErrorBus errors;

  /// Renouvellement en cours, partagé par les requêtes concurrentes.
  Future<SessionTokens?>? _refreshing;

  static const _retriedKey = 'omeo.retried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final current = await tokens.read();
    if (current != null) {
      options.headers['Authorization'] = 'Bearer ${current.access}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final code = _problemCode(err);
    final alreadyRetried = err.requestOptions.extra[_retriedKey] == true;

    if (err.response?.statusCode == 401 &&
        code == ProblemCodes.tokenExpired &&
        !alreadyRetried) {
      // Si une autre requête a déjà renouvelé la session pendant que
      // celle-ci attendait, on rejoue directement avec le nouveau jeton.
      final sent = err.requestOptions.headers['Authorization'];
      final current = await tokens.read();
      final renewed = current != null && sent != 'Bearer ${current.access}'
          ? current
          : await _refreshOnce();
      if (renewed == null) {
        handler.reject(err);
        return;
      }
      try {
        final options = err.requestOptions
          ..extra[_retriedKey] = true
          ..headers['Authorization'] = 'Bearer ${renewed.access}';
        handler.resolve(await dio.fetch<Object?>(options));
      } on DioException catch (retryError) {
        handler.reject(retryError);
      }
      return;
    }

    if (err.response?.statusCode == 401 &&
        code == ProblemCodes.notAuthenticated) {
      // La session n'est perdue que si la requête portait le jeton courant.
      // Une requête partie sans jeton (avant la connexion, ou rejouée) ne
      // doit pas effacer la session ouverte entre-temps.
      final sent = err.requestOptions.headers['Authorization'];
      final current = await tokens.read();
      if (current != null && sent == 'Bearer ${current.access}') {
        await tokens.clear();
        errors.emit(const SignedOut());
      }
    }
    handler.next(err);
  }

  Future<SessionTokens?> _refreshOnce() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<SessionTokens?> _doRefresh() async {
    final current = await tokens.read();
    if (current == null) return null;
    try {
      final renewed = await refresh(current.refresh);
      await tokens.write(renewed);
      return renewed;
    } on Object {
      // Refresh rejoué ou révoqué : la session est perdue.
      await tokens.clear();
      errors.emit(const SignedOut());
      return null;
    }
  }

  static String? _problemCode(DioException err) {
    final data = err.response?.data;
    return data is Map<String, dynamic> ? data['code'] as String? : null;
  }
}

/// Publie les erreurs globales (426, 403 plan_required, 429…) sur le bus.
class GlobalErrorInterceptor extends Interceptor {
  GlobalErrorInterceptor(this.errors);

  final GlobalErrorBus errors;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final failure = failureFromDio(err);
    // La déconnexion est gérée par AuthInterceptor.
    if (failure.code != ProblemCodes.notAuthenticated) errors.report(failure);
    handler.next(err);
  }
}

/// Journal des requêtes, réservé au debug : méthode, chemin, statut, durée,
/// code d'erreur et request_id. Jamais de corps, de paramètres ni d'en-têtes
/// (jetons, mots de passe, données de santé).
class RequestLogInterceptor extends Interceptor {
  RequestLogInterceptor(this.log);

  final void Function(String line) log;

  static const _startKey = 'omeo.log.start';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _write(response.requestOptions, response.statusCode, null);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final data = err.response?.data;
    final code = data is Map<String, dynamic> ? data['code'] : null;
    final id = data is Map<String, dynamic> ? data['request_id'] : null;
    final fields = data is Map<String, dynamic> ? data['errors'] : null;
    final detail = [
      if (code != null) '$code',
      // Champs refusés et codes de validation : jamais les valeurs.
      if (fields != null) 'errors=${_fieldCodes(fields).join(',')}',
      if (id != null) 'request_id=$id',
      if (err.response == null) err.type.name,
    ].join(' ');
    _write(err.requestOptions, err.response?.statusCode, detail);
    handler.next(err);
  }

  /// `{"profile": {"height_cm": [{"code": "min_value"}]}}` devient
  /// `profile.height_cm:min_value`.
  static Iterable<String> _fieldCodes(Object? node, [String path = '']) sync* {
    if (node is Map<String, dynamic>) {
      final code = node['code'];
      if (code is String && node.containsKey('message')) {
        yield '${path.isEmpty ? '-' : path}:$code';
        return;
      }
      for (final e in node.entries) {
        yield* _fieldCodes(e.value, path.isEmpty ? e.key : '$path.${e.key}');
      }
    } else if (node is List) {
      for (final (i, item) in node.indexed) {
        final isError = item is Map<String, dynamic> && item['message'] != null;
        yield* _fieldCodes(item, isError ? path : '$path[$i]');
      }
    }
  }

  void _write(RequestOptions o, int? status, String? detail) {
    final start = o.extra[_startKey];
    final ms = start is DateTime
        ? DateTime.now().difference(start).inMilliseconds
        : null;
    final path = o.uri.path;
    final suffix = detail == null || detail.isEmpty ? '' : ' $detail';
    log(
      '[API] ${o.method} $path → ${status ?? '-'}'
      '${ms == null ? '' : ' ${ms}ms'}$suffix',
    );
  }
}

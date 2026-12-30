import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

/// Réponse GET gardée sur l'appareil.
typedef CachedResponse = ({String body, DateTime storedAt});

/// Stockage des réponses GET (SQLite dans l'app, mémoire dans les tests).
abstract interface class ResponseCache {
  Future<CachedResponse?> read(String key);
  Future<void> write(String key, String body, DateTime storedAt);

  /// Tout effacer : changement de compte, déconnexion.
  Future<void> clear();
}

/// Cache en mémoire (tests, flavor mock).
final class MemoryResponseCache implements ResponseCache {
  final _entries = <String, CachedResponse>{};

  @override
  Future<CachedResponse?> read(String key) async => _entries[key];

  @override
  Future<void> write(String key, String body, DateTime storedAt) async =>
      _entries[key] = (body: body, storedAt: storedAt);

  @override
  Future<void> clear() async => _entries.clear();
}

/// Contenus qui changent peu (catalogues, recettes, programmes, articles,
/// configuration) : 1 h. Tout le reste, surtout `/me/*` : 5 min.
const _stablePrefixes = [
  '/app/',
  '/billing/plans',
  '/blog/articles',
  '/blog/pillars',
  '/challenges',
  '/dishes',
  '/exercises',
  '/faq',
  '/foods',
  '/legal',
  '/links',
  '/plants',
  '/programs',
  '/recipes',
  '/workouts',
];

Duration cacheFreshness(Uri uri) {
  final path = uri.path;
  final i = path.indexOf('/api/v1');
  final route = i < 0 ? path : path.substring(i + 7);
  // Les commentaires bougent vite, même sous un article.
  return _stablePrefixes.any(route.startsWith) && !route.contains('/comments')
      ? const Duration(hours: 1)
      : const Duration(minutes: 5);
}

/// Clé de zone : les clés de cache lues pendant un chargement y sont
/// collectées (voir [collectCacheKeys]).
const _keysZoneKey = #omeo.cache.keys;

/// Exécute [load] en notant les clés de cache des GET qu'il déclenche :
/// l'appelant sait ainsi quelles mises à jour d'arrière-plan le concernent.
Future<T> collectCacheKeys<T>(Set<String> keys, Future<T> Function() load) =>
    runZoned(load, zoneValues: {_keysZoneKey: keys});

/// Lecture hors ligne d'abord, puis cache, puis réseau :
///
/// - GET déjà en cache : la réponse gardée est rendue tout de suite (même
///   hors ligne), puis relue en arrière-plan ; si elle a changé, elle est
///   enregistrée et sa clé est publiée sur [updates].
/// - Après une écriture réussie (POST, PATCH…), les réponses plus anciennes
///   repassent d'abord par le réseau, le cache servant de repli hors ligne :
///   l'écran ne montre jamais un état antérieur à ce que l'utilisateur
///   vient d'enregistrer.
/// - Hors ligne et sans cache : échec immédiat, sans attendre le délai.
///
/// Jamais mis en cache : `/auth/*`, les réponses non JSON, les erreurs.
class HttpCacheInterceptor extends Interceptor {
  HttpCacheInterceptor({
    required this.cache,
    required this.isOnline,
    this.freshFor = cacheFreshness,
    StreamController<String>? updates,
  }) : _updates = updates ?? StreamController<String>.broadcast();

  final ResponseCache cache;
  final Future<bool> Function() isOnline;

  /// Durée pendant laquelle une réponse gardée est servie sans relecture.
  final Duration Function(Uri uri) freshFor;

  /// Client qui relit en arrière-plan (celui qui porte cet intercepteur).
  late Dio dio;

  final StreamController<String> _updates;
  final _revalidating = <String>{};
  DateTime _lastWriteAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// Clés dont la réponse a changé après une relecture d'arrière-plan.
  Stream<String> get updates => _updates.stream;

  static const _keyExtra = 'omeo.cache.key';
  static const _revalidateExtra = 'omeo.cache.revalidate';
  static const _fallbackExtra = 'omeo.cache.fallback';
  static const _previousExtra = 'omeo.cache.previous';

  /// En-tête ajouté aux réponses servies depuis le cache.
  static const cacheHeader = 'x-omeo-cache';

  static bool _cacheable(RequestOptions o) =>
      o.method == 'GET' &&
      o.responseType == ResponseType.json &&
      !o.uri.path.contains('/auth/');

  static String keyOf(RequestOptions o) =>
      '${o.uri}|${o.headers['Accept-Language'] ?? ''}';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_cacheable(options)) {
      handler.next(options);
      return;
    }
    final key = keyOf(options);
    (Zone.current[_keysZoneKey] as Set<String>?)?.add(key);
    options.extra[_keyExtra] = key;
    if (options.extra[_revalidateExtra] == true) {
      handler.next(options);
      return;
    }

    final cached = await _read(key);
    final online = await isOnline();
    if (cached == null) {
      if (online) {
        handler.next(options);
      } else {
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            message: 'Hors ligne, aucune donnée en cache.',
          ),
        );
      }
      return;
    }

    // Écriture plus récente que la réponse gardée : réseau d'abord.
    if (online && cached.storedAt.isBefore(_lastWriteAt)) {
      options.extra[_fallbackExtra] = cached.body;
      handler.next(options);
      return;
    }

    handler.resolve(_response(options, cached.body), true);
    final age = DateTime.now().difference(cached.storedAt);
    if (online && age >= freshFor(options.uri)) {
      unawaited(_revalidate(options, key, cached.body));
    }
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final o = response.requestOptions;
    final key = o.extra[_keyExtra] as String?;
    final fromCache = response.headers.value(cacheHeader) != null;
    if (!fromCache && o.method != 'GET' && (response.statusCode ?? 0) < 400) {
      _lastWriteAt = DateTime.now();
    }
    if (key != null && !fromCache && response.statusCode == 200) {
      final body = jsonEncode(response.data);
      await _write(key, body);
      final previous = o.extra[_previousExtra] as String?;
      if (o.extra[_revalidateExtra] == true && previous != body) {
        _updates.add(key);
      }
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final fallback = err.requestOptions.extra[_fallbackExtra] as String?;
    final network = err.response == null && err.type != DioExceptionType.cancel;
    if (fallback != null && network) {
      handler.resolve(_response(err.requestOptions, fallback));
      return;
    }
    handler.next(err);
  }

  Future<void> _revalidate(
    RequestOptions options,
    String key,
    String body,
  ) async {
    if (!_revalidating.add(key)) return;
    try {
      await dio.fetch<dynamic>(
        options.copyWith(
          extra: {
            ...options.extra,
            _revalidateExtra: true,
            _previousExtra: body,
          },
        ),
      );
    } on Object {
      // Relecture d'arrière-plan : la réponse gardée reste affichée.
    } finally {
      _revalidating.remove(key);
    }
  }

  Future<CachedResponse?> _read(String key) async {
    try {
      return await cache.read(key);
    } on Object {
      return null;
    }
  }

  Future<void> _write(String key, String body) async {
    try {
      await cache.write(key, body, DateTime.now());
    } on Object {
      // Cache indisponible : la réponse réseau est rendue quand même.
    }
  }

  static Response<dynamic> _response(RequestOptions o, String body) =>
      Response<dynamic>(
        requestOptions: o,
        data: jsonDecode(body),
        statusCode: 200,
        headers: Headers.fromMap({
          cacheHeader: ['hit'],
          Headers.contentTypeHeader: [Headers.jsonContentType],
        }),
      );

  Future<void> dispose() => _updates.close();
}

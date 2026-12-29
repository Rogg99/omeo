import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/core/offline/offline_image.dart';
import 'package:omeo_client/http_cache.dart';

/// Serveur factice : renvoie la valeur courante de [body].
class _Server implements HttpClientAdapter {
  Object body = {'v': 1};
  bool down = false;
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add('${options.method} ${options.uri.path}');
    if (down) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

typedef _Client = ({
  Dio dio,
  _Server server,
  HttpCacheInterceptor cache,
  MemoryResponseCache store,
});

_Client _client({bool online = true, Duration fresh = Duration.zero}) {
  final server = _Server();
  final store = MemoryResponseCache();
  final isOnline = online;
  final cache = HttpCacheInterceptor(
    cache: store,
    isOnline: () async => isOnline,
    freshFor: (_) => fresh,
  );
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = server
    ..interceptors.add(cache);
  cache.dio = dio;
  addTearDown(cache.dispose);
  return (dio: dio, server: server, cache: cache, store: store);
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  test('premier GET : réseau, puis réponse gardée', () async {
    final c = _client();
    final r = await c.dio.get<dynamic>('/recipes');
    expect(r.data, {'v': 1});
    expect(c.server.paths, ['GET /api/v1/recipes']);
  });

  test('GET en cache : réponse gardée tout de suite, puis relecture et '
      'publication si elle a changé', () async {
    final c = _client();
    await c.dio.get<dynamic>('/me/home');
    c.server.body = {'v': 2};
    final updates = <String>[];
    c.cache.updates.listen(updates.add);

    final r = await c.dio.get<dynamic>('/me/home');
    expect(r.data, {'v': 1});
    expect(r.headers.value(HttpCacheInterceptor.cacheHeader), 'hit');
    await _settle();
    expect(c.server.paths, hasLength(2));
    expect(updates, hasLength(1));

    final again = await c.dio.get<dynamic>('/me/home');
    expect(again.data, {'v': 2});
  });

  test('réponse encore fraîche : aucune relecture', () async {
    final c = _client(fresh: const Duration(hours: 1));
    await c.dio.get<dynamic>('/recipes');
    await c.dio.get<dynamic>('/recipes');
    await _settle();
    expect(c.server.paths, hasLength(1));
  });

  test('après une écriture : réseau d’abord', () async {
    final c = _client(fresh: const Duration(hours: 1));
    await c.dio.get<dynamic>('/me/day');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await c.dio.post<dynamic>('/me/meals', data: {'x': 1});
    c.server.body = {'v': 2};
    final r = await c.dio.get<dynamic>('/me/day');
    expect(r.data, {'v': 2});
  });

  test('après une écriture, hors réseau : repli sur le cache', () async {
    final c = _client(fresh: const Duration(hours: 1));
    await c.dio.get<dynamic>('/me/day');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await c.dio.post<dynamic>('/me/meals', data: {'x': 1});
    c.server.down = true;
    final r = await c.dio.get<dynamic>('/me/day');
    expect(r.data, {'v': 1});
  });

  test('hors ligne sans cache : échec immédiat, aucun appel', () async {
    final c = _client(online: false);
    await expectLater(
      c.dio.get<dynamic>('/me/home'),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
    expect(c.server.paths, isEmpty);
  });

  test('/auth/* jamais en cache', () async {
    final c = _client();
    await c.dio.get<dynamic>('/auth/email/verify');
    await c.dio.get<dynamic>('/auth/email/verify');
    expect(c.server.paths, hasLength(2));
    expect(await c.store.read('x'), isNull);
  });

  test('collectCacheKeys note les GET lancés pendant le chargement', () async {
    final c = _client();
    final keys = <String>{};
    await collectCacheKeys(keys, () => c.dio.get<dynamic>('/programs'));
    expect(keys.single, startsWith('https://api.test/api/v1/programs'));
  });

  test('durées : 1 h pour les contenus stables, 5 min sinon', () {
    Duration of(String p) => cacheFreshness(Uri.parse('https://a/api/v1$p'));
    expect(of('/recipes/12'), const Duration(hours: 1));
    expect(of('/blog/articles/x'), const Duration(hours: 1));
    expect(of('/blog/articles/x/comments'), const Duration(minutes: 5));
    expect(of('/me/home'), const Duration(minutes: 5));
  });

  test('clé d’image : sans signature, tailles distinctes', () {
    expect(
      offlineImageKey(
        'https://cdn/m/p.jpg?X-Amz-Signature=a&X-Amz-Expires=60&w=400',
      ),
      'https://cdn/m/p.jpg?w=400',
    );
    expect(
      offlineImageKey('https://cdn/m/p.jpg?Expires=1&Signature=s'),
      'https://cdn/m/p.jpg',
    );
    expect(offlineImageKey('https://cdn/m/p.jpg'), 'https://cdn/m/p.jpg');
  });
}

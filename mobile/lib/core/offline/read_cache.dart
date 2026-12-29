import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/offline/offline_database.dart';
import 'package:omeo/core/offline/offline_image.dart';
import 'package:omeo/core/offline/offline_queue.dart';
import 'package:omeo_client/http_cache.dart';

/// Stockage des réponses GET (SQLite ; remplacé en mémoire dans les tests).
final responseCacheProvider = Provider<ResponseCache>(
  (ref) => DriftResponseCache(ref.watch(offlineDatabaseProvider)),
);

/// Cache des lectures du client API : hors ligne d'abord, puis cache, puis
/// réseau (voir [HttpCacheInterceptor]).
final httpCacheProvider = Provider<HttpCacheInterceptor>((ref) {
  final interceptor = HttpCacheInterceptor(
    cache: ref.watch(responseCacheProvider),
    isOnline: () async {
      try {
        return await ref.read(connectivityProvider.future);
      } on Object {
        return true;
      }
    },
  );
  ref.onDispose(interceptor.dispose);
  return interceptor;
});

/// Charge [load] et se recharge dès qu'une relecture d'arrière-plan apporte
/// une réponse différente pour l'un des GET qu'il a faits : l'écran montre
/// d'abord le cache, puis les données fraîches, sans clignoter (Riverpod
/// garde la valeur précédente pendant le rechargement).
Future<T> cachedLoad<T>(Ref ref, Future<T> Function() load) {
  final keys = <String>{};
  final sub = ref.read(httpCacheProvider).updates.listen((key) {
    if (keys.contains(key)) ref.invalidateSelf();
  });
  ref.onDispose(sub.cancel);
  return collectCacheKeys(keys, load);
}

/// Efface les lectures et les images gardées hors ligne (propres à un
/// compte). Remplacé dans le flavor mock, qui n'a pas de cache sur disque.
final localDataCleanerProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    await ref.read(responseCacheProvider).clear();
    await clearOfflineImages();
  },
);

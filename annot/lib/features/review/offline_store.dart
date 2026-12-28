import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:path_provider/path_provider.dart';

/// Avis pas encore envoyé (hors ligne, ou dans la fenêtre d'annulation).
typedef PendingReview = ({String analysisId, AnnotationReviewInput input});

/// Avis en attente gardés sur le téléphone (F12) : une fermeture de l'app
/// ou une coupure réseau ne perd aucun avis. Ils repartent à l'ouverture
/// de la série suivante ; un nouvel avis sur la même analyse remplace le
/// précédent côté serveur.
abstract interface class OfflineReviewStore {
  Future<List<PendingReview>> load();
  Future<void> save(List<PendingReview> reviews);
}

/// Fichier JSON dans le dossier privé de l'app (jamais partagé ni
/// sauvegardé dans le cloud du téléphone).
final class FileOfflineReviewStore implements OfflineReviewStore {
  const FileOfflineReviewStore();

  static const _name = 'annot_pending_reviews.json';

  Future<File> _file() async =>
      File('${(await getApplicationSupportDirectory()).path}/$_name');

  @override
  Future<List<PendingReview>> load() async {
    try {
      final file = await _file();
      if (!file.existsSync()) return const [];
      final rows = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [
        for (final row in rows.cast<Map<String, dynamic>>())
          (
            analysisId: row['analysis_id'] as String,
            input: AnnotationReviewInput.fromJson(
              row['input'] as Map<String, dynamic>,
            ),
          ),
      ];
    } on Object {
      return const []; // fichier illisible : rien à renvoyer
    }
  }

  @override
  Future<void> save(List<PendingReview> reviews) async {
    final file = await _file();
    if (reviews.isEmpty) {
      if (file.existsSync()) await file.delete();
      return;
    }
    await file.writeAsString(
      jsonEncode([
        for (final review in reviews)
          {'analysis_id': review.analysisId, 'input': review.input.toJson()},
      ]),
      flush: true,
    );
  }
}

final offlineReviewStoreProvider = Provider<OfflineReviewStore>(
  (ref) => const FileOfflineReviewStore(),
);

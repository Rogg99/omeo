import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';

AnnotationCard card(String id, {String label = 'Ndolé'}) => AnnotationCard(
  analysisId: id,
  photoUrl: 'https://photos.test/$id.jpg',
  thumbUrl: 'https://photos.test/$id-t.jpg',
  predicted: AnnotationCardPredicted(
    key: 'ndole',
    label: label,
    confidencePercent: 42,
  ),
  alternatives: [
    AnnotationCardAlternativesInner(
      key: 'eru',
      label: 'Eru',
      probabilityPercent: 30,
    ),
  ],
);

/// Dépôt en mémoire : file fixe, avis enregistrés, échecs programmables.
class FakeAnnotRepository implements AnnotRepository {
  FakeAnnotRepository({List<AnnotationCard>? cards})
    : cards = cards ?? [card('a1'), card('a2'), card('a3')];

  List<AnnotationCard> cards;
  final reviews = <(String, AnnotationReviewInput)>[];

  /// Échecs à lever, dans l'ordre, aux prochains envois d'avis.
  final reviewFailures = <ApiFailure>[];
  ApiFailure? queueFailure;
  int queueCalls = 0;

  @override
  Future<List<AnnotationCard>> queue({String? dish}) async {
    queueCalls++;
    if (queueFailure case final failure?) throw failure;
    return cards;
  }

  @override
  Future<void> review(String analysisId, AnnotationReviewInput input) async {
    if (reviewFailures.isNotEmpty) throw reviewFailures.removeAt(0);
    reviews.add((analysisId, input));
  }

  @override
  Future<AnnotationCandidates> candidates(String predictedKey) async =>
      AnnotationCandidates(
        items: [
          AnnotationCandidatesItemsInner(
            key: 'okok',
            name: 'Okok',
            family: AnnotationDishFamily.sauce,
          ),
          AnnotationCandidatesItemsInner(
            key: 'koki',
            name: 'Koki',
            family: AnnotationDishFamily.fritter,
          ),
        ],
        families: [AnnotationDishFamily.sauce, AnnotationDishFamily.fritter],
      );

  @override
  Future<Tokens> login({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> logout() async {}

  @override
  Future<Annotator> annotator() => throw UnimplementedError();

  @override
  Future<Annotator> acceptInvitation(String code) => throw UnimplementedError();
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_ingredient.dart';
import 'package:omeo_api/src/model/annotation_card_predicted.dart';
import 'package:omeo_api/src/model/annotation_vote.dart';
import 'package:omeo_api/src/model/annotation_card_alternatives_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_dispute.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationDispute {
  /// Returns a new [AnnotationDispute] instance.
  AnnotationDispute({
    required this.analysisId,

    required this.photoUrl,

    required this.thumbUrl,

    required this.predicted,

    required this.alternatives,

    required this.items,

    required this.reviewsCount,

    required this.disputedAt,

    required this.votes,
  });

  @JsonKey(name: r'analysis_id', required: true, includeIfNull: false)
  final String analysisId;

  /// Photo anonymisée (1 280 px), URL signée de courte durée
  @JsonKey(name: r'photo_url', required: true, includeIfNull: false)
  final String photoUrl;

  /// Vignette 320 px, URL signée de courte durée
  @JsonKey(name: r'thumb_url', required: true, includeIfNull: false)
  final String thumbUrl;

  @JsonKey(name: r'predicted', required: true, includeIfNull: false)
  final AnnotationCardPredicted predicted;

  @JsonKey(name: r'alternatives', required: true, includeIfNull: false)
  final List<AnnotationCardAlternativesInner> alternatives;

  /// Ingrédients reconnus par le scan (F6)
  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<AnnotationIngredient> items;

  // minimum: 0
  @JsonKey(name: r'reviews_count', required: true, includeIfNull: false)
  final int reviewsCount;

  @JsonKey(name: r'disputed_at', required: true, includeIfNull: true)
  final DateTime? disputedAt;

  @JsonKey(name: r'votes', required: true, includeIfNull: false)
  final List<AnnotationVote> votes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationDispute &&
          other.analysisId == analysisId &&
          other.photoUrl == photoUrl &&
          other.thumbUrl == thumbUrl &&
          other.predicted == predicted &&
          other.alternatives == alternatives &&
          other.items == items &&
          other.reviewsCount == reviewsCount &&
          other.disputedAt == disputedAt &&
          other.votes == votes;

  @override
  int get hashCode =>
      analysisId.hashCode +
      photoUrl.hashCode +
      thumbUrl.hashCode +
      predicted.hashCode +
      alternatives.hashCode +
      items.hashCode +
      reviewsCount.hashCode +
      (disputedAt == null ? 0 : disputedAt.hashCode) +
      votes.hashCode;

  factory AnnotationDispute.fromJson(Map<String, dynamic> json) =>
      _$AnnotationDisputeFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationDisputeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

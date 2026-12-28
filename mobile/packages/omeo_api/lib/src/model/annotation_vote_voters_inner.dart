//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_tier.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_vote_voters_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationVoteVotersInner {
  /// Returns a new [AnnotationVoteVotersInner] instance.
  AnnotationVoteVotersInner({
    required this.tier,

    required this.reliabilityPercent,
  });

  @JsonKey(name: r'tier', required: true, includeIfNull: false)
  final AnnotatorTier tier;

  // minimum: 0
  // maximum: 100
  @JsonKey(name: r'reliability_percent', required: true, includeIfNull: true)
  final int? reliabilityPercent;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationVoteVotersInner &&
          other.tier == tier &&
          other.reliabilityPercent == reliabilityPercent;

  @override
  int get hashCode =>
      tier.hashCode +
      (reliabilityPercent == null ? 0 : reliabilityPercent.hashCode);

  factory AnnotationVoteVotersInner.fromJson(Map<String, dynamic> json) =>
      _$AnnotationVoteVotersInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationVoteVotersInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

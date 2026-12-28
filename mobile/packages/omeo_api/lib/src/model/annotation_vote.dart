//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_vote_dish.dart';
import 'package:omeo_api/src/model/annotation_vote_voters_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_vote.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationVote {
  /// Returns a new [AnnotationVote] instance.
  AnnotationVote({
    required this.dish,

    required this.unusable,

    required this.count,

    required this.voters,
  });

  @JsonKey(name: r'dish', required: true, includeIfNull: true)
  final AnnotationVoteDish? dish;

  @JsonKey(name: r'unusable', required: true, includeIfNull: false)
  final bool unusable;

  // minimum: 1
  @JsonKey(name: r'count', required: true, includeIfNull: false)
  final int count;

  /// Fiabilité de chaque votant, sans identité
  @JsonKey(name: r'voters', required: true, includeIfNull: false)
  final List<AnnotationVoteVotersInner> voters;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationVote &&
          other.dish == dish &&
          other.unusable == unusable &&
          other.count == count &&
          other.voters == voters;

  @override
  int get hashCode =>
      (dish == null ? 0 : dish.hashCode) +
      unusable.hashCode +
      count.hashCode +
      voters.hashCode;

  factory AnnotationVote.fromJson(Map<String, dynamic> json) =>
      _$AnnotationVoteFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationVoteToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_annotator_detail_all_of_breakdown.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnnotatorDetailAllOfBreakdown {
  /// Returns a new [AdminAnnotatorDetailAllOfBreakdown] instance.
  AdminAnnotatorDetailAllOfBreakdown({
    required this.correct,

    required this.wrong,

    required this.skip,
  });

  @JsonKey(name: r'correct', required: true, includeIfNull: false)
  final int correct;

  @JsonKey(name: r'wrong', required: true, includeIfNull: false)
  final int wrong;

  @JsonKey(name: r'skip', required: true, includeIfNull: false)
  final int skip;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnnotatorDetailAllOfBreakdown &&
          other.correct == correct &&
          other.wrong == wrong &&
          other.skip == skip;

  @override
  int get hashCode => correct.hashCode + wrong.hashCode + skip.hashCode;

  factory AdminAnnotatorDetailAllOfBreakdown.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminAnnotatorDetailAllOfBreakdownFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminAnnotatorDetailAllOfBreakdownToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

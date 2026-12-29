//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_payroll_week.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorPayrollWeek {
  /// Returns a new [AnnotatorPayrollWeek] instance.
  AnnotatorPayrollWeek({
    required this.start,

    required this.end,

    required this.correct,

    required this.pending,

    required this.notCounted,

    required this.earnedCents,
  });

  @JsonKey(name: r'start', required: true, includeIfNull: false)
  final DateTime start;

  @JsonKey(name: r'end', required: true, includeIfNull: false)
  final DateTime end;

  /// Retours corrects payables jugés cette semaine
  // minimum: 0
  @JsonKey(name: r'correct', required: true, includeIfNull: false)
  final int correct;

  /// Avis pas encore jugés, comptés la semaine de leur verdict
  // minimum: 0
  @JsonKey(name: r'pending', required: true, includeIfNull: false)
  final int pending;

  /// Jugés faux, trop rapides ou donnés hors 🟢 🟡
  // minimum: 0
  @JsonKey(name: r'not_counted', required: true, includeIfNull: false)
  final int notCounted;

  // minimum: 0
  @JsonKey(name: r'earned_cents', required: true, includeIfNull: false)
  final int earnedCents;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorPayrollWeek &&
          other.start == start &&
          other.end == end &&
          other.correct == correct &&
          other.pending == pending &&
          other.notCounted == notCounted &&
          other.earnedCents == earnedCents;

  @override
  int get hashCode =>
      start.hashCode +
      end.hashCode +
      correct.hashCode +
      pending.hashCode +
      notCounted.hashCode +
      earnedCents.hashCode;

  factory AnnotatorPayrollWeek.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorPayrollWeekFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorPayrollWeekToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

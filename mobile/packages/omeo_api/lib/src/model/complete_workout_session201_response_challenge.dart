//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'complete_workout_session201_response_challenge.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CompleteWorkoutSession201ResponseChallenge {
  /// Returns a new [CompleteWorkoutSession201ResponseChallenge] instance.
  CompleteWorkoutSession201ResponseChallenge({
    required this.id,

    required this.name,

    required this.day,

    required this.validated,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  // minimum: 1
  @JsonKey(name: r'day', required: true, includeIfNull: false)
  final int day;

  @JsonKey(name: r'validated', required: true, includeIfNull: false)
  final bool validated;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompleteWorkoutSession201ResponseChallenge &&
          other.id == id &&
          other.name == name &&
          other.day == day &&
          other.validated == validated;

  @override
  int get hashCode =>
      id.hashCode + name.hashCode + day.hashCode + validated.hashCode;

  factory CompleteWorkoutSession201ResponseChallenge.fromJson(
    Map<String, dynamic> json,
  ) => _$CompleteWorkoutSession201ResponseChallengeFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CompleteWorkoutSession201ResponseChallengeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

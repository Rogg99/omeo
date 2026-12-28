//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contributions.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Contributions {
  /// Returns a new [Contributions] instance.
  Contributions({required this.confirmedCorrections});

  // minimum: 0
  @JsonKey(name: r'confirmed_corrections', required: true, includeIfNull: false)
  final int confirmedCorrections;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Contributions &&
          other.confirmedCorrections == confirmedCorrections;

  @override
  int get hashCode => confirmedCorrections.hashCode;

  factory Contributions.fromJson(Map<String, dynamic> json) =>
      _$ContributionsFromJson(json);

  Map<String, dynamic> toJson() => _$ContributionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

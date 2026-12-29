//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_payroll_row_all_of_annotator.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminPayrollRowAllOfAnnotator {
  /// Returns a new [AdminPayrollRowAllOfAnnotator] instance.
  AdminPayrollRowAllOfAnnotator({
    required this.id,

    required this.name,

    required this.country,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminPayrollRowAllOfAnnotator &&
          other.id == id &&
          other.name == name &&
          other.country == country;

  @override
  int get hashCode => id.hashCode + name.hashCode + country.hashCode;

  factory AdminPayrollRowAllOfAnnotator.fromJson(Map<String, dynamic> json) =>
      _$AdminPayrollRowAllOfAnnotatorFromJson(json);

  Map<String, dynamic> toJson() => _$AdminPayrollRowAllOfAnnotatorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

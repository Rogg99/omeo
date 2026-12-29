//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_seed_moments_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminSeedMomentsRequest {
  /// Returns a new [AdminSeedMomentsRequest] instance.
  AdminSeedMomentsRequest({required this.year});

  // minimum: 2026
  // maximum: 2100
  @JsonKey(name: r'year', required: true, includeIfNull: false)
  final int year;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminSeedMomentsRequest && other.year == year;

  @override
  int get hashCode => year.hashCode;

  factory AdminSeedMomentsRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminSeedMomentsRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdminSeedMomentsRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

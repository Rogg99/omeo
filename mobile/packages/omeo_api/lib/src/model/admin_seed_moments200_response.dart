//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_seed_moments200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminSeedMoments200Response {
  /// Returns a new [AdminSeedMoments200Response] instance.
  AdminSeedMoments200Response({required this.created});

  @JsonKey(name: r'created', required: true, includeIfNull: false)
  final int created;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminSeedMoments200Response && other.created == created;

  @override
  int get hashCode => created.hashCode;

  factory AdminSeedMoments200Response.fromJson(Map<String, dynamic> json) =>
      _$AdminSeedMoments200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminSeedMoments200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_plan_web_product_ids.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminPlanWebProductIds {
  /// Returns a new [AdminPlanWebProductIds] instance.
  AdminPlanWebProductIds({this.chariow, this.stripe});

  @JsonKey(name: r'chariow', required: false, includeIfNull: false)
  final String? chariow;

  @JsonKey(name: r'stripe', required: false, includeIfNull: false)
  final String? stripe;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminPlanWebProductIds &&
          other.chariow == chariow &&
          other.stripe == stripe;

  @override
  int get hashCode => chariow.hashCode + stripe.hashCode;

  factory AdminPlanWebProductIds.fromJson(Map<String, dynamic> json) =>
      _$AdminPlanWebProductIdsFromJson(json);

  Map<String, dynamic> toJson() => _$AdminPlanWebProductIdsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

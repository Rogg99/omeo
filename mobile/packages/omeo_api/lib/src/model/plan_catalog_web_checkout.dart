//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plan_catalog_web_checkout.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PlanCatalogWebCheckout {
  /// Returns a new [PlanCatalogWebCheckout] instance.
  PlanCatalogWebCheckout({
    required this.available,

    required this.phoneRequired,
  });

  @JsonKey(name: r'available', required: true, includeIfNull: false)
  final bool available;

  /// Chariow : numéro de téléphone exigé au paiement
  @JsonKey(name: r'phone_required', required: true, includeIfNull: false)
  final bool phoneRequired;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlanCatalogWebCheckout &&
          other.available == available &&
          other.phoneRequired == phoneRequired;

  @override
  int get hashCode => available.hashCode + phoneRequired.hashCode;

  factory PlanCatalogWebCheckout.fromJson(Map<String, dynamic> json) =>
      _$PlanCatalogWebCheckoutFromJson(json);

  Map<String, dynamic> toJson() => _$PlanCatalogWebCheckoutToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

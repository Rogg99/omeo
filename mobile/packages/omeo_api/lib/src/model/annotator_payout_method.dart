//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_payout_method.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorPayoutMethod {
  /// Returns a new [AnnotatorPayoutMethod] instance.
  AnnotatorPayoutMethod({
    required this.country,

    required this.operators,

    required this.operator_,

    required this.phoneMasked,

    required this.holderName,

    required this.legalName,

    required this.verified,

    required this.pendingVerification,
  });

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  /// Opérateurs mobile money du pays (mtn_momo, orange_money, wave…)
  @JsonKey(name: r'operators', required: true, includeIfNull: false)
  final List<String> operators;

  @JsonKey(name: r'operator', required: true, includeIfNull: true)
  final String? operator_;

  /// Numéro vérifié masqué, jamais en entier
  @JsonKey(name: r'phone_masked', required: true, includeIfNull: true)
  final String? phoneMasked;

  @JsonKey(name: r'holder_name', required: true, includeIfNull: true)
  final String? holderName;

  @JsonKey(name: r'legal_name', required: true, includeIfNull: true)
  final String? legalName;

  @JsonKey(name: r'verified', required: true, includeIfNull: false)
  final bool verified;

  /// Un code SMS attend d être saisi
  @JsonKey(name: r'pending_verification', required: true, includeIfNull: false)
  final bool pendingVerification;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorPayoutMethod &&
          other.country == country &&
          other.operators == operators &&
          other.operator_ == operator_ &&
          other.phoneMasked == phoneMasked &&
          other.holderName == holderName &&
          other.legalName == legalName &&
          other.verified == verified &&
          other.pendingVerification == pendingVerification;

  @override
  int get hashCode =>
      country.hashCode +
      operators.hashCode +
      (operator_ == null ? 0 : operator_.hashCode) +
      (phoneMasked == null ? 0 : phoneMasked.hashCode) +
      (holderName == null ? 0 : holderName.hashCode) +
      (legalName == null ? 0 : legalName.hashCode) +
      verified.hashCode +
      pendingVerification.hashCode;

  factory AnnotatorPayoutMethod.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorPayoutMethodFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorPayoutMethodToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

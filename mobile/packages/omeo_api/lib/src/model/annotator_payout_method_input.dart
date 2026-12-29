//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_payout_method_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorPayoutMethodInput {
  /// Returns a new [AnnotatorPayoutMethodInput] instance.
  AnnotatorPayoutMethodInput({
    required this.operator_,

    required this.phone,

    required this.holderName,

    required this.legalName,

    required this.ownerConfirmed,
  });

  @JsonKey(name: r'operator', required: true, includeIfNull: false)
  final String operator_;

  /// Format international (+237…). Vide pour garder le numéro déjà vérifié
  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  /// Titulaire du compte mobile money
  @JsonKey(name: r'holder_name', required: true, includeIfNull: false)
  final String holderName;

  @JsonKey(name: r'legal_name', required: true, includeIfNull: false)
  final String legalName;

  /// Le compte appartient à l annotateur ; doit valoir true
  @JsonKey(name: r'owner_confirmed', required: true, includeIfNull: false)
  final bool ownerConfirmed;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorPayoutMethodInput &&
          other.operator_ == operator_ &&
          other.phone == phone &&
          other.holderName == holderName &&
          other.legalName == legalName &&
          other.ownerConfirmed == ownerConfirmed;

  @override
  int get hashCode =>
      operator_.hashCode +
      phone.hashCode +
      holderName.hashCode +
      legalName.hashCode +
      ownerConfirmed.hashCode;

  factory AnnotatorPayoutMethodInput.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorPayoutMethodInputFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorPayoutMethodInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

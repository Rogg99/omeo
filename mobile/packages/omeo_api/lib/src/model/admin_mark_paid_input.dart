//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_mark_paid_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminMarkPaidInput {
  /// Returns a new [AdminMarkPaidInput] instance.
  AdminMarkPaidInput({
    required this.reference,

    required this.paidOn,

    required this.uploadId,
  });

  /// Identifiant de la transaction mobile money
  @JsonKey(name: r'reference', required: true, includeIfNull: false)
  final String reference;

  @JsonKey(name: r'paid_on', required: true, includeIfNull: false)
  final DateTime paidOn;

  /// Preuve téléversée par adminCreatePaymentProofUpload
  @JsonKey(name: r'upload_id', required: true, includeIfNull: false)
  final String uploadId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminMarkPaidInput &&
          other.reference == reference &&
          other.paidOn == paidOn &&
          other.uploadId == uploadId;

  @override
  int get hashCode => reference.hashCode + paidOn.hashCode + uploadId.hashCode;

  factory AdminMarkPaidInput.fromJson(Map<String, dynamic> json) =>
      _$AdminMarkPaidInputFromJson(json);

  Map<String, dynamic> toJson() => _$AdminMarkPaidInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

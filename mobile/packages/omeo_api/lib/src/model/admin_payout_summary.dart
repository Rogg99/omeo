//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_payout_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminPayoutSummary {
  /// Returns a new [AdminPayoutSummary] instance.
  AdminPayoutSummary({
    required this.operator_,

    required this.phoneMasked,

    required this.verified,

    required this.changedAt,
  });

  @JsonKey(name: r'operator', required: true, includeIfNull: true)
  final String? operator_;

  /// Jamais en clair dans l'admin
  @JsonKey(name: r'phone_masked', required: true, includeIfNull: true)
  final String? phoneMasked;

  @JsonKey(name: r'verified', required: true, includeIfNull: false)
  final bool verified;

  @JsonKey(name: r'changed_at', required: true, includeIfNull: true)
  final DateTime? changedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminPayoutSummary &&
          other.operator_ == operator_ &&
          other.phoneMasked == phoneMasked &&
          other.verified == verified &&
          other.changedAt == changedAt;

  @override
  int get hashCode =>
      (operator_ == null ? 0 : operator_.hashCode) +
      (phoneMasked == null ? 0 : phoneMasked.hashCode) +
      verified.hashCode +
      (changedAt == null ? 0 : changedAt.hashCode);

  factory AdminPayoutSummary.fromJson(Map<String, dynamic> json) =>
      _$AdminPayoutSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$AdminPayoutSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/analysis_review_status.dart';
import 'package:omeo_api/src/model/verified_dish.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'meal_verification.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MealVerification {
  /// Returns a new [MealVerification] instance.
  MealVerification({
    required this.status,

    required this.dish,

    required this.applyAvailable,
  });

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AnalysisReviewStatus status;

  @JsonKey(name: r'dish', required: true, includeIfNull: true)
  final VerifiedDish? dish;

  /// Vrai quand le plat vérifié diffère du repas, a une fiche, et que l offre a moins de 7 jours.
  @JsonKey(name: r'apply_available', required: true, includeIfNull: false)
  final bool applyAvailable;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealVerification &&
          other.status == status &&
          other.dish == dish &&
          other.applyAvailable == applyAvailable;

  @override
  int get hashCode =>
      status.hashCode +
      (dish == null ? 0 : dish.hashCode) +
      applyAvailable.hashCode;

  factory MealVerification.fromJson(Map<String, dynamic> json) =>
      _$MealVerificationFromJson(json);

  Map<String, dynamic> toJson() => _$MealVerificationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

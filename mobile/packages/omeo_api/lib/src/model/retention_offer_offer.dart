//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'retention_offer_offer.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RetentionOfferOffer {
  /// Returns a new [RetentionOfferOffer] instance.
  RetentionOfferOffer({this.percent, this.months, this.days, this.code});

  @JsonKey(name: r'percent', required: false, includeIfNull: false)
  final int? percent;

  @JsonKey(name: r'months', required: false, includeIfNull: false)
  final int? months;

  @JsonKey(name: r'days', required: false, includeIfNull: false)
  final int? days;

  @JsonKey(name: r'code', required: false, includeIfNull: false)
  final String? code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetentionOfferOffer &&
          other.percent == percent &&
          other.months == months &&
          other.days == days &&
          other.code == code;

  @override
  int get hashCode =>
      percent.hashCode + months.hashCode + days.hashCode + code.hashCode;

  factory RetentionOfferOffer.fromJson(Map<String, dynamic> json) =>
      _$RetentionOfferOfferFromJson(json);

  Map<String, dynamic> toJson() => _$RetentionOfferOfferToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_listening_survey90d.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingListeningSurvey90d {
  /// Returns a new [MarketingListeningSurvey90d] instance.
  MarketingListeningSurvey90d({
    this.total,

    this.promoters,

    this.detractors,

    this.sum,
  });

  @JsonKey(name: r'total', required: false, includeIfNull: false)
  final int? total;

  @JsonKey(name: r'promoters', required: false, includeIfNull: false)
  final int? promoters;

  @JsonKey(name: r'detractors', required: false, includeIfNull: false)
  final int? detractors;

  @JsonKey(name: r'sum', required: false, includeIfNull: false)
  final int? sum;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingListeningSurvey90d &&
          other.total == total &&
          other.promoters == promoters &&
          other.detractors == detractors &&
          other.sum == sum;

  @override
  int get hashCode =>
      total.hashCode +
      promoters.hashCode +
      detractors.hashCode +
      (sum == null ? 0 : sum.hashCode);

  factory MarketingListeningSurvey90d.fromJson(Map<String, dynamic> json) =>
      _$MarketingListeningSurvey90dFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingListeningSurvey90dToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

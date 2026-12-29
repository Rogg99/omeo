//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_overview_retention.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingOverviewRetention {
  /// Returns a new [MarketingOverviewRetention] instance.
  MarketingOverviewRetention({required this.offered, required this.accepted});

  @JsonKey(name: r'offered', required: true, includeIfNull: false)
  final int offered;

  @JsonKey(name: r'accepted', required: true, includeIfNull: false)
  final int accepted;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingOverviewRetention &&
          other.offered == offered &&
          other.accepted == accepted;

  @override
  int get hashCode => offered.hashCode + accepted.hashCode;

  factory MarketingOverviewRetention.fromJson(Map<String, dynamic> json) =>
      _$MarketingOverviewRetentionFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingOverviewRetentionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

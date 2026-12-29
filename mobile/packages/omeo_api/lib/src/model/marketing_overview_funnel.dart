//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_overview_funnel.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingOverviewFunnel {
  /// Returns a new [MarketingOverviewFunnel] instance.
  MarketingOverviewFunnel({
    required this.signups,

    required this.firstScan,

    required this.subscribers,
  });

  @JsonKey(name: r'signups', required: true, includeIfNull: false)
  final int signups;

  @JsonKey(name: r'first_scan', required: true, includeIfNull: false)
  final int firstScan;

  @JsonKey(name: r'subscribers', required: true, includeIfNull: false)
  final int subscribers;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingOverviewFunnel &&
          other.signups == signups &&
          other.firstScan == firstScan &&
          other.subscribers == subscribers;

  @override
  int get hashCode =>
      signups.hashCode + firstScan.hashCode + subscribers.hashCode;

  factory MarketingOverviewFunnel.fromJson(Map<String, dynamic> json) =>
      _$MarketingOverviewFunnelFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingOverviewFunnelToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_asset_check_report.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingAssetCheckReport {
  /// Returns a new [MarketingAssetCheckReport] instance.
  MarketingAssetCheckReport({this.ok, this.problems, this.healthTopic});

  @JsonKey(name: r'ok', required: false, includeIfNull: false)
  final bool? ok;

  @JsonKey(name: r'problems', required: false, includeIfNull: false)
  final List<String>? problems;

  @JsonKey(name: r'health_topic', required: false, includeIfNull: false)
  final bool? healthTopic;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingAssetCheckReport &&
          other.ok == ok &&
          other.problems == problems &&
          other.healthTopic == healthTopic;

  @override
  int get hashCode => ok.hashCode + problems.hashCode + healthTopic.hashCode;

  factory MarketingAssetCheckReport.fromJson(Map<String, dynamic> json) =>
      _$MarketingAssetCheckReportFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingAssetCheckReportToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

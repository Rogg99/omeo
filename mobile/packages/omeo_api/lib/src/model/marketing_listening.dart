//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/marketing_listening_reports_inner.dart';
import 'package:omeo_api/src/model/marketing_listening_survey90d.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_listening.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingListening {
  /// Returns a new [MarketingListening] instance.
  MarketingListening({
    required this.survey90d,

    required this.reports,

    required this.ambassadors,

    required this.founders,
  });

  @JsonKey(name: r'survey_90d', required: true, includeIfNull: false)
  final MarketingListeningSurvey90d survey90d;

  @JsonKey(name: r'reports', required: true, includeIfNull: false)
  final List<MarketingListeningReportsInner> reports;

  @JsonKey(name: r'ambassadors', required: true, includeIfNull: false)
  final int ambassadors;

  @JsonKey(name: r'founders', required: true, includeIfNull: false)
  final int founders;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingListening &&
          other.survey90d == survey90d &&
          other.reports == reports &&
          other.ambassadors == ambassadors &&
          other.founders == founders;

  @override
  int get hashCode =>
      survey90d.hashCode +
      reports.hashCode +
      ambassadors.hashCode +
      founders.hashCode;

  factory MarketingListening.fromJson(Map<String, dynamic> json) =>
      _$MarketingListeningFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingListeningToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

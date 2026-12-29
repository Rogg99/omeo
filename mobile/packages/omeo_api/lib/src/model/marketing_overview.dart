//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/marketing_overview_funnel.dart';
import 'package:omeo_api/src/model/marketing_overview_retention.dart';
import 'package:omeo_api/src/model/marketing_overview_sources_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_overview.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingOverview {
  /// Returns a new [MarketingOverview] instance.
  MarketingOverview({
    required this.funnel,

    required this.sources,

    required this.touches30d,

    required this.atRisk,

    required this.pendingDecisions,

    required this.retention,

    required this.frozenCountries,
  });

  @JsonKey(name: r'funnel', required: true, includeIfNull: false)
  final MarketingOverviewFunnel funnel;

  @JsonKey(name: r'sources', required: true, includeIfNull: false)
  final List<MarketingOverviewSourcesInner> sources;

  @JsonKey(name: r'touches_30d', required: true, includeIfNull: false)
  final Map<String, int> touches30d;

  @JsonKey(name: r'at_risk', required: true, includeIfNull: false)
  final int atRisk;

  @JsonKey(name: r'pending_decisions', required: true, includeIfNull: false)
  final int pendingDecisions;

  @JsonKey(name: r'retention', required: true, includeIfNull: false)
  final MarketingOverviewRetention retention;

  @JsonKey(name: r'frozen_countries', required: true, includeIfNull: false)
  final List<String> frozenCountries;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingOverview &&
          other.funnel == funnel &&
          other.sources == sources &&
          other.touches30d == touches30d &&
          other.atRisk == atRisk &&
          other.pendingDecisions == pendingDecisions &&
          other.retention == retention &&
          other.frozenCountries == frozenCountries;

  @override
  int get hashCode =>
      funnel.hashCode +
      sources.hashCode +
      touches30d.hashCode +
      atRisk.hashCode +
      pendingDecisions.hashCode +
      retention.hashCode +
      frozenCountries.hashCode;

  factory MarketingOverview.fromJson(Map<String, dynamic> json) =>
      _$MarketingOverviewFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingOverviewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

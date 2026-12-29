//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_overview_sources_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingOverviewSourcesInner {
  /// Returns a new [MarketingOverviewSourcesInner] instance.
  MarketingOverviewSourcesInner({required this.source_, required this.n});

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final String source_;

  @JsonKey(name: r'n', required: true, includeIfNull: false)
  final int n;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingOverviewSourcesInner &&
          other.source_ == source_ &&
          other.n == n;

  @override
  int get hashCode => source_.hashCode + n.hashCode;

  factory MarketingOverviewSourcesInner.fromJson(Map<String, dynamic> json) =>
      _$MarketingOverviewSourcesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingOverviewSourcesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

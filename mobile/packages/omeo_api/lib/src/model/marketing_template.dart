//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/marketing_asset_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_template.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingTemplate {
  /// Returns a new [MarketingTemplate] instance.
  MarketingTemplate({
    required this.id,

    required this.code,

    required this.kind,

    required this.series,

    required this.spec,

    required this.approved,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final MarketingAssetKind kind;

  @JsonKey(name: r'series', required: true, includeIfNull: false)
  final String series;

  @JsonKey(name: r'spec', required: true, includeIfNull: false)
  final Map<String, Object> spec;

  @JsonKey(name: r'approved', required: true, includeIfNull: false)
  final bool approved;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingTemplate &&
          other.id == id &&
          other.code == code &&
          other.kind == kind &&
          other.series == series &&
          other.spec == spec &&
          other.approved == approved;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      kind.hashCode +
      series.hashCode +
      spec.hashCode +
      approved.hashCode;

  factory MarketingTemplate.fromJson(Map<String, dynamic> json) =>
      _$MarketingTemplateFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingTemplateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

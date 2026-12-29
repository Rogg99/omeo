//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/locale.dart';
import 'package:omeo_api/src/model/marketing_asset_check_report.dart';
import 'package:omeo_api/src/model/marketing_asset_kind.dart';
import 'package:omeo_api/src/model/marketing_asset_status.dart';
import 'package:omeo_api/src/model/marketing_asset_storyboard_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_asset.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingAsset {
  /// Returns a new [MarketingAsset] instance.
  MarketingAsset({
    required this.id,

    required this.template,

    required this.kind,

    required this.locale,

    required this.country,

    required this.moment,

    required this.texts,

    required this.status,

    required this.checkReport,

    required this.hasSvg,

    required this.storyboard,

    required this.subtitles,

    required this.fileKey,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'template', required: true, includeIfNull: false)
  final String template;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final MarketingAssetKind kind;

  @JsonKey(name: r'locale', required: true, includeIfNull: false)
  final Locale locale;

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

  @JsonKey(name: r'moment', required: true, includeIfNull: true)
  final String? moment;

  @JsonKey(name: r'texts', required: true, includeIfNull: false)
  final Map<String, String> texts;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final MarketingAssetStatus status;

  @JsonKey(name: r'check_report', required: true, includeIfNull: false)
  final MarketingAssetCheckReport checkReport;

  @JsonKey(name: r'has_svg', required: true, includeIfNull: false)
  final bool hasSvg;

  @JsonKey(name: r'storyboard', required: true, includeIfNull: false)
  final List<MarketingAssetStoryboardInner> storyboard;

  /// Sous-titres SRT
  @JsonKey(name: r'subtitles', required: true, includeIfNull: false)
  final String subtitles;

  /// Rendu final (PNG, PDF, MP4), vide tant que le worker de rendu n'est pas passé
  @JsonKey(name: r'file_key', required: true, includeIfNull: false)
  final String fileKey;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingAsset &&
          other.id == id &&
          other.template == template &&
          other.kind == kind &&
          other.locale == locale &&
          other.country == country &&
          other.moment == moment &&
          other.texts == texts &&
          other.status == status &&
          other.checkReport == checkReport &&
          other.hasSvg == hasSvg &&
          other.storyboard == storyboard &&
          other.subtitles == subtitles &&
          other.fileKey == fileKey &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      template.hashCode +
      kind.hashCode +
      locale.hashCode +
      country.hashCode +
      (moment == null ? 0 : moment.hashCode) +
      texts.hashCode +
      status.hashCode +
      checkReport.hashCode +
      hasSvg.hashCode +
      storyboard.hashCode +
      subtitles.hashCode +
      fileKey.hashCode +
      createdAt.hashCode;

  factory MarketingAsset.fromJson(Map<String, dynamic> json) =>
      _$MarketingAssetFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingAssetToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

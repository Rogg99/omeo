//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/locale.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_asset_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingAssetInput {
  /// Returns a new [MarketingAssetInput] instance.
  MarketingAssetInput({
    required this.template,

    required this.locale,

    this.country,

    required this.texts,

    this.qrUrl,
  });

  @JsonKey(name: r'template', required: true, includeIfNull: false)
  final String template;

  @JsonKey(name: r'locale', required: true, includeIfNull: false)
  final Locale locale;

  @JsonKey(name: r'country', required: false, includeIfNull: false)
  final String? country;

  @JsonKey(name: r'texts', required: true, includeIfNull: false)
  final Map<String, String> texts;

  @JsonKey(name: r'qr_url', required: false, includeIfNull: false)
  final String? qrUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingAssetInput &&
          other.template == template &&
          other.locale == locale &&
          other.country == country &&
          other.texts == texts &&
          other.qrUrl == qrUrl;

  @override
  int get hashCode =>
      template.hashCode +
      locale.hashCode +
      country.hashCode +
      texts.hashCode +
      qrUrl.hashCode;

  factory MarketingAssetInput.fromJson(Map<String, dynamic> json) =>
      _$MarketingAssetInputFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingAssetInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

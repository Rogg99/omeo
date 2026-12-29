//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_asset_storyboard_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingAssetStoryboardInner {
  /// Returns a new [MarketingAssetStoryboardInner] instance.
  MarketingAssetStoryboardInner({
    required this.scene,

    required this.seconds,

    required this.text,
  });

  @JsonKey(name: r'scene', required: true, includeIfNull: false)
  final String scene;

  @JsonKey(name: r'seconds', required: true, includeIfNull: false)
  final num seconds;

  @JsonKey(name: r'text', required: true, includeIfNull: false)
  final String text;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingAssetStoryboardInner &&
          other.scene == scene &&
          other.seconds == seconds &&
          other.text == text;

  @override
  int get hashCode => scene.hashCode + seconds.hashCode + text.hashCode;

  factory MarketingAssetStoryboardInner.fromJson(Map<String, dynamic> json) =>
      _$MarketingAssetStoryboardInnerFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingAssetStoryboardInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

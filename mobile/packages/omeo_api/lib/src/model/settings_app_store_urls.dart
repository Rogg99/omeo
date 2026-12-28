//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'settings_app_store_urls.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SettingsAppStoreUrls {
  /// Returns a new [SettingsAppStoreUrls] instance.
  SettingsAppStoreUrls({this.googlePlay, this.appStore});

  @JsonKey(name: r'google_play', required: false, includeIfNull: false)
  final String? googlePlay;

  @JsonKey(name: r'app_store', required: false, includeIfNull: false)
  final String? appStore;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsAppStoreUrls &&
          other.googlePlay == googlePlay &&
          other.appStore == appStore;

  @override
  int get hashCode => googlePlay.hashCode + appStore.hashCode;

  factory SettingsAppStoreUrls.fromJson(Map<String, dynamic> json) =>
      _$SettingsAppStoreUrlsFromJson(json);

  Map<String, dynamic> toJson() => _$SettingsAppStoreUrlsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

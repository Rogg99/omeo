//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'settings_beta.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SettingsBeta {
  /// Returns a new [SettingsBeta] instance.
  SettingsBeta({
    this.enabled,

    this.latestVersion,

    this.androidUrl,

    this.iosUrl,
  });

  @JsonKey(name: r'enabled', required: false, includeIfNull: false)
  final bool? enabled;

  @JsonKey(name: r'latest_version', required: false, includeIfNull: false)
  final String? latestVersion;

  /// Lien de test Google Play ou APK
  @JsonKey(name: r'android_url', required: false, includeIfNull: false)
  final String? androidUrl;

  /// Lien public TestFlight
  @JsonKey(name: r'ios_url', required: false, includeIfNull: false)
  final String? iosUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsBeta &&
          other.enabled == enabled &&
          other.latestVersion == latestVersion &&
          other.androidUrl == androidUrl &&
          other.iosUrl == iosUrl;

  @override
  int get hashCode =>
      enabled.hashCode +
      latestVersion.hashCode +
      androidUrl.hashCode +
      iosUrl.hashCode;

  factory SettingsBeta.fromJson(Map<String, dynamic> json) =>
      _$SettingsBetaFromJson(json);

  Map<String, dynamic> toJson() => _$SettingsBetaToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

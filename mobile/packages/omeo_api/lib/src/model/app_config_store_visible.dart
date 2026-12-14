//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'app_config_store_visible.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppConfigStoreVisible {
  /// Returns a new [AppConfigStoreVisible] instance.
  AppConfigStoreVisible({this.googlePlay, this.appStore});

  @JsonKey(name: r'google_play', required: false, includeIfNull: false)
  final bool? googlePlay;

  @JsonKey(name: r'app_store', required: false, includeIfNull: false)
  final bool? appStore;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppConfigStoreVisible &&
          other.googlePlay == googlePlay &&
          other.appStore == appStore;

  @override
  int get hashCode => googlePlay.hashCode + appStore.hashCode;

  factory AppConfigStoreVisible.fromJson(Map<String, dynamic> json) =>
      _$AppConfigStoreVisibleFromJson(json);

  Map<String, dynamic> toJson() => _$AppConfigStoreVisibleToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

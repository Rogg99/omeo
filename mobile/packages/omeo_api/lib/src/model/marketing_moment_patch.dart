//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_moment_patch.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingMomentPatch {
  /// Returns a new [MarketingMomentPatch] instance.
  MarketingMomentPatch({
    this.title,

    this.message,

    this.countries,

    this.startsOn,

    this.endsOn,

    this.weight,

    this.deeplink,

    this.status,
  });

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'title', required: false, includeIfNull: false)
  final Map<String, String>? title;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'message', required: false, includeIfNull: false)
  final Map<String, String>? message;

  @JsonKey(name: r'countries', required: false, includeIfNull: false)
  final List<String>? countries;

  @JsonKey(name: r'starts_on', required: false, includeIfNull: false)
  final DateTime? startsOn;

  @JsonKey(name: r'ends_on', required: false, includeIfNull: false)
  final DateTime? endsOn;

  // minimum: 0
  // maximum: 100
  @JsonKey(name: r'weight', required: false, includeIfNull: false)
  final int? weight;

  @JsonKey(name: r'deeplink', required: false, includeIfNull: false)
  final String? deeplink;

  @JsonKey(name: r'status', required: false, includeIfNull: false)
  final MarketingMomentPatchStatusEnum? status;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingMomentPatch &&
          other.title == title &&
          other.message == message &&
          other.countries == countries &&
          other.startsOn == startsOn &&
          other.endsOn == endsOn &&
          other.weight == weight &&
          other.deeplink == deeplink &&
          other.status == status;

  @override
  int get hashCode =>
      title.hashCode +
      message.hashCode +
      countries.hashCode +
      startsOn.hashCode +
      endsOn.hashCode +
      weight.hashCode +
      deeplink.hashCode +
      status.hashCode;

  factory MarketingMomentPatch.fromJson(Map<String, dynamic> json) =>
      _$MarketingMomentPatchFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingMomentPatchToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MarketingMomentPatchStatusEnum {
  @JsonValue(r'planned')
  planned(r'planned'),
  @JsonValue(r'suspended')
  suspended(r'suspended');

  const MarketingMomentPatchStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

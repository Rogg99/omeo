//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/marketing_moment_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_moment_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingMomentInput {
  /// Returns a new [MarketingMomentInput] instance.
  MarketingMomentInput({
    required this.code,

    required this.kind,

    required this.title,

    required this.message,

    this.countries,

    required this.startsOn,

    required this.endsOn,

    this.isLunar,

    this.religious,

    this.weight,

    this.deeplink,
  });

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final MarketingMomentKind kind;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final Map<String, String> title;

  /// Admin uniquement. Clés = codes de langue.
  @JsonKey(name: r'message', required: true, includeIfNull: false)
  final Map<String, String> message;

  @JsonKey(name: r'countries', required: false, includeIfNull: false)
  final List<String>? countries;

  @JsonKey(name: r'starts_on', required: true, includeIfNull: false)
  final DateTime startsOn;

  @JsonKey(name: r'ends_on', required: true, includeIfNull: false)
  final DateTime endsOn;

  @JsonKey(name: r'is_lunar', required: false, includeIfNull: false)
  final bool? isLunar;

  @JsonKey(name: r'religious', required: false, includeIfNull: false)
  final bool? religious;

  // minimum: 0
  // maximum: 100
  @JsonKey(name: r'weight', required: false, includeIfNull: false)
  final int? weight;

  @JsonKey(name: r'deeplink', required: false, includeIfNull: false)
  final String? deeplink;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingMomentInput &&
          other.code == code &&
          other.kind == kind &&
          other.title == title &&
          other.message == message &&
          other.countries == countries &&
          other.startsOn == startsOn &&
          other.endsOn == endsOn &&
          other.isLunar == isLunar &&
          other.religious == religious &&
          other.weight == weight &&
          other.deeplink == deeplink;

  @override
  int get hashCode =>
      code.hashCode +
      kind.hashCode +
      title.hashCode +
      message.hashCode +
      countries.hashCode +
      startsOn.hashCode +
      endsOn.hashCode +
      isLunar.hashCode +
      religious.hashCode +
      weight.hashCode +
      deeplink.hashCode;

  factory MarketingMomentInput.fromJson(Map<String, dynamic> json) =>
      _$MarketingMomentInputFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingMomentInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

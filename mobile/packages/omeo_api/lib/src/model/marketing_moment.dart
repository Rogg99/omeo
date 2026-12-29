//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/marketing_moment_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_moment.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingMoment {
  /// Returns a new [MarketingMoment] instance.
  MarketingMoment({
    required this.id,

    required this.code,

    required this.kind,

    required this.title,

    required this.message,

    required this.countries,

    required this.startsOn,

    required this.endsOn,

    required this.isLunar,

    required this.religious,

    required this.weight,

    required this.deeplink,

    required this.status,

    required this.stepsDone,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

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

  @JsonKey(name: r'countries', required: true, includeIfNull: false)
  final List<String> countries;

  @JsonKey(name: r'starts_on', required: true, includeIfNull: false)
  final DateTime startsOn;

  @JsonKey(name: r'ends_on', required: true, includeIfNull: false)
  final DateTime endsOn;

  /// Date indicative, à confirmer selon l'observation
  @JsonKey(name: r'is_lunar', required: true, includeIfNull: false)
  final bool isLunar;

  @JsonKey(name: r'religious', required: true, includeIfNull: false)
  final bool religious;

  @JsonKey(name: r'weight', required: true, includeIfNull: false)
  final int weight;

  @JsonKey(name: r'deeplink', required: true, includeIfNull: false)
  final String deeplink;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final MarketingMomentStatusEnum status;

  @JsonKey(name: r'steps_done', required: true, includeIfNull: false)
  final List<MarketingMomentStepsDoneEnum> stepsDone;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingMoment &&
          other.id == id &&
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
          other.deeplink == deeplink &&
          other.status == status &&
          other.stepsDone == stepsDone;

  @override
  int get hashCode =>
      id.hashCode +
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
      deeplink.hashCode +
      status.hashCode +
      stepsDone.hashCode;

  factory MarketingMoment.fromJson(Map<String, dynamic> json) =>
      _$MarketingMomentFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingMomentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MarketingMomentStatusEnum {
  @JsonValue(r'planned')
  planned(r'planned'),
  @JsonValue(r'preparing')
  preparing(r'preparing'),
  @JsonValue(r'running')
  running(r'running'),
  @JsonValue(r'done')
  done(r'done'),
  @JsonValue(r'suspended')
  suspended(r'suspended');

  const MarketingMomentStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MarketingMomentStepsDoneEnum {
  @JsonValue(r'prepare')
  prepare(r'prepare'),
  @JsonValue(r'partners')
  partners(r'partners'),
  @JsonValue(r'announce')
  announce(r'announce'),
  @JsonValue(r'eve')
  eve(r'eve'),
  @JsonValue(r'day')
  day(r'day'),
  @JsonValue(r'recap')
  recap(r'recap'),
  @JsonValue(r'measure')
  measure(r'measure');

  const MarketingMomentStepsDoneEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

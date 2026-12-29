//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum MarketingMomentKind {
  @JsonValue(r'religious')
  religious(r'religious'),
  @JsonValue(r'health_day')
  healthDay(r'health_day'),
  @JsonValue(r'national')
  national(r'national'),
  @JsonValue(r'sport')
  sport(r'sport'),
  @JsonValue(r'season')
  season(r'season'),
  @JsonValue(r'commercial')
  commercial(r'commercial');

  const MarketingMomentKind(this.value);

  final String value;

  @override
  String toString() => value;
}

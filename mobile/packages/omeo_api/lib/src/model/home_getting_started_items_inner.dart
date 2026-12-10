//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'home_getting_started_items_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HomeGettingStartedItemsInner {
  /// Returns a new [HomeGettingStartedItemsInner] instance.
  HomeGettingStartedItemsInner({required this.kind, required this.done});

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final HomeGettingStartedItemsInnerKindEnum kind;

  @JsonKey(name: r'done', required: true, includeIfNull: false)
  final bool done;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HomeGettingStartedItemsInner &&
          other.kind == kind &&
          other.done == done;

  @override
  int get hashCode => kind.hashCode + done.hashCode;

  factory HomeGettingStartedItemsInner.fromJson(Map<String, dynamic> json) =>
      _$HomeGettingStartedItemsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$HomeGettingStartedItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum HomeGettingStartedItemsInnerKindEnum {
  @JsonValue(r'profile')
  profile(r'profile'),
  @JsonValue(r'first_meal')
  firstMeal(r'first_meal'),
  @JsonValue(r'connect_health')
  connectHealth(r'connect_health'),
  @JsonValue(r'first_water')
  firstWater(r'first_water');

  const HomeGettingStartedItemsInnerKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

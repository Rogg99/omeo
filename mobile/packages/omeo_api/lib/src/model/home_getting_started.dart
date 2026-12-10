//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/home_getting_started_items_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'home_getting_started.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HomeGettingStarted {
  /// Returns a new [HomeGettingStarted] instance.
  HomeGettingStarted({
    required this.done,

    required this.total,

    required this.items,
  });

  // minimum: 0
  @JsonKey(name: r'done', required: true, includeIfNull: false)
  final int done;

  // minimum: 1
  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<HomeGettingStartedItemsInner> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HomeGettingStarted &&
          other.done == done &&
          other.total == total &&
          other.items == items;

  @override
  int get hashCode => done.hashCode + total.hashCode + items.hashCode;

  factory HomeGettingStarted.fromJson(Map<String, dynamic> json) =>
      _$HomeGettingStartedFromJson(json);

  Map<String, dynamic> toJson() => _$HomeGettingStartedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

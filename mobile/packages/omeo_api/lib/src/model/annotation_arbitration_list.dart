//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_dispute.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotation_arbitration_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotationArbitrationList {
  /// Returns a new [AnnotationArbitrationList] instance.
  AnnotationArbitrationList({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<AnnotationDispute> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotationArbitrationList && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory AnnotationArbitrationList.fromJson(Map<String, dynamic> json) =>
      _$AnnotationArbitrationListFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotationArbitrationListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

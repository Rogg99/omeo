//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotation_card.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'get_annotation_queue200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GetAnnotationQueue200Response {
  /// Returns a new [GetAnnotationQueue200Response] instance.
  GetAnnotationQueue200Response({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<AnnotationCard> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GetAnnotationQueue200Response && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory GetAnnotationQueue200Response.fromJson(Map<String, dynamic> json) =>
      _$GetAnnotationQueue200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GetAnnotationQueue200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/marketing_template.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_list_marketing_templates200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminListMarketingTemplates200Response {
  /// Returns a new [AdminListMarketingTemplates200Response] instance.
  AdminListMarketingTemplates200Response({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<MarketingTemplate> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminListMarketingTemplates200Response && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory AdminListMarketingTemplates200Response.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminListMarketingTemplates200ResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminListMarketingTemplates200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_revise_marketing_asset_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminReviseMarketingAssetRequest {
  /// Returns a new [AdminReviseMarketingAssetRequest] instance.
  AdminReviseMarketingAssetRequest({required this.texts});

  @JsonKey(name: r'texts', required: true, includeIfNull: false)
  final Map<String, String> texts;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminReviseMarketingAssetRequest && other.texts == texts;

  @override
  int get hashCode => texts.hashCode;

  factory AdminReviseMarketingAssetRequest.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminReviseMarketingAssetRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminReviseMarketingAssetRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

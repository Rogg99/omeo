//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_listening_reports_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarketingListeningReportsInner {
  /// Returns a new [MarketingListeningReportsInner] instance.
  MarketingListeningReportsInner({required this.month, required this.body});

  @JsonKey(name: r'month', required: true, includeIfNull: false)
  final DateTime month;

  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final Map<String, Object> body;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketingListeningReportsInner &&
          other.month == month &&
          other.body == body;

  @override
  int get hashCode => month.hashCode + body.hashCode;

  factory MarketingListeningReportsInner.fromJson(Map<String, dynamic> json) =>
      _$MarketingListeningReportsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingListeningReportsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

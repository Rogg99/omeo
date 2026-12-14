//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'report_blog_comment_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReportBlogCommentRequest {
  /// Returns a new [ReportBlogCommentRequest] instance.
  ReportBlogCommentRequest({required this.reason});

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final ReportBlogCommentRequestReasonEnum reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportBlogCommentRequest && other.reason == reason;

  @override
  int get hashCode => reason.hashCode;

  factory ReportBlogCommentRequest.fromJson(Map<String, dynamic> json) =>
      _$ReportBlogCommentRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ReportBlogCommentRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ReportBlogCommentRequestReasonEnum {
  @JsonValue(r'spam')
  spam(r'spam'),
  @JsonValue(r'abuse')
  abuse(r'abuse'),
  @JsonValue(r'misinformation')
  misinformation(r'misinformation'),
  @JsonValue(r'other')
  other(r'other');

  const ReportBlogCommentRequestReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

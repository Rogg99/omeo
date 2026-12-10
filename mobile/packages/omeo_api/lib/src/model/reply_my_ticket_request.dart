//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'reply_my_ticket_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReplyMyTicketRequest {
  /// Returns a new [ReplyMyTicketRequest] instance.
  ReplyMyTicketRequest({required this.body, this.attachmentIds});

  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final String body;

  @JsonKey(name: r'attachment_ids', required: false, includeIfNull: false)
  final List<String>? attachmentIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReplyMyTicketRequest &&
          other.body == body &&
          other.attachmentIds == attachmentIds;

  @override
  int get hashCode => body.hashCode + attachmentIds.hashCode;

  factory ReplyMyTicketRequest.fromJson(Map<String, dynamic> json) =>
      _$ReplyMyTicketRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ReplyMyTicketRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

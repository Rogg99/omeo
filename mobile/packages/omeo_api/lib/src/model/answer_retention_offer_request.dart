//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'answer_retention_offer_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnswerRetentionOfferRequest {
  /// Returns a new [AnswerRetentionOfferRequest] instance.
  AnswerRetentionOfferRequest({required this.accept});

  @JsonKey(name: r'accept', required: true, includeIfNull: false)
  final bool accept;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnswerRetentionOfferRequest && other.accept == accept;

  @override
  int get hashCode => accept.hashCode;

  factory AnswerRetentionOfferRequest.fromJson(Map<String, dynamic> json) =>
      _$AnswerRetentionOfferRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AnswerRetentionOfferRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

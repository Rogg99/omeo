//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_ad_campaign_action_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAdCampaignActionRequest {
  /// Returns a new [AdminAdCampaignActionRequest] instance.
  AdminAdCampaignActionRequest({
    required this.action,

    this.day,

    this.spentCents,

    this.installs,
  });

  @JsonKey(name: r'action', required: true, includeIfNull: false)
  final AdminAdCampaignActionRequestActionEnum action;

  @JsonKey(name: r'day', required: false, includeIfNull: false)
  final DateTime? day;

  // minimum: 0
  @JsonKey(name: r'spent_cents', required: false, includeIfNull: false)
  final int? spentCents;

  // minimum: 0
  @JsonKey(name: r'installs', required: false, includeIfNull: false)
  final int? installs;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAdCampaignActionRequest &&
          other.action == action &&
          other.day == day &&
          other.spentCents == spentCents &&
          other.installs == installs;

  @override
  int get hashCode =>
      action.hashCode + day.hashCode + spentCents.hashCode + installs.hashCode;

  factory AdminAdCampaignActionRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminAdCampaignActionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdminAdCampaignActionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminAdCampaignActionRequestActionEnum {
  @JsonValue(r'pause')
  pause(r'pause'),
  @JsonValue(r'resume')
  resume(r'resume'),
  @JsonValue(r'end')
  end(r'end'),
  @JsonValue(r'spend')
  spend(r'spend');

  const AdminAdCampaignActionRequestActionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

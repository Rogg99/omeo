//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/partner_stage.dart';
import 'package:omeo_api/src/model/partner_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'partner_patch.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PartnerPatch {
  /// Returns a new [PartnerPatch] instance.
  PartnerPatch({
    this.name,

    this.kind,

    this.city,

    this.website,

    this.contactEmail,

    this.audienceSize,

    this.notes,

    this.stage,

    this.reward,
  });

  @JsonKey(name: r'name', required: false, includeIfNull: false)
  final String? name;

  @JsonKey(name: r'kind', required: false, includeIfNull: false)
  final PartnerKind? kind;

  @JsonKey(name: r'city', required: false, includeIfNull: false)
  final String? city;

  @JsonKey(name: r'website', required: false, includeIfNull: false)
  final String? website;

  @JsonKey(name: r'contact_email', required: false, includeIfNull: false)
  final String? contactEmail;

  // minimum: 0
  @JsonKey(name: r'audience_size', required: false, includeIfNull: false)
  final int? audienceSize;

  @JsonKey(name: r'notes', required: false, includeIfNull: false)
  final String? notes;

  @JsonKey(name: r'stage', required: false, includeIfNull: false)
  final PartnerStage? stage;

  @JsonKey(name: r'reward', required: false, includeIfNull: false)
  final String? reward;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PartnerPatch &&
          other.name == name &&
          other.kind == kind &&
          other.city == city &&
          other.website == website &&
          other.contactEmail == contactEmail &&
          other.audienceSize == audienceSize &&
          other.notes == notes &&
          other.stage == stage &&
          other.reward == reward;

  @override
  int get hashCode =>
      name.hashCode +
      kind.hashCode +
      city.hashCode +
      website.hashCode +
      contactEmail.hashCode +
      audienceSize.hashCode +
      notes.hashCode +
      stage.hashCode +
      reward.hashCode;

  factory PartnerPatch.fromJson(Map<String, dynamic> json) =>
      _$PartnerPatchFromJson(json);

  Map<String, dynamic> toJson() => _$PartnerPatchToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

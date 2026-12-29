//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/partner_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'partner_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PartnerInput {
  /// Returns a new [PartnerInput] instance.
  PartnerInput({
    required this.name,

    required this.kind,

    required this.country,

    this.city,

    this.website,

    this.contactEmail,

    this.audienceSize,

    this.notes,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final PartnerKind kind;

  @JsonKey(name: r'country', required: true, includeIfNull: false)
  final String country;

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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PartnerInput &&
          other.name == name &&
          other.kind == kind &&
          other.country == country &&
          other.city == city &&
          other.website == website &&
          other.contactEmail == contactEmail &&
          other.audienceSize == audienceSize &&
          other.notes == notes;

  @override
  int get hashCode =>
      name.hashCode +
      kind.hashCode +
      country.hashCode +
      city.hashCode +
      website.hashCode +
      contactEmail.hashCode +
      audienceSize.hashCode +
      notes.hashCode;

  factory PartnerInput.fromJson(Map<String, dynamic> json) =>
      _$PartnerInputFromJson(json);

  Map<String, dynamic> toJson() => _$PartnerInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

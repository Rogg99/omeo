//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/beta_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'beta_tester.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BetaTester {
  /// Returns a new [BetaTester] instance.
  BetaTester({
    required this.id,

    required this.email,

    this.name,

    required this.platform,

    this.locale,

    this.country,

    required this.status,

    required this.createdAt,

    this.confirmedAt,

    this.decidedAt,

    this.lastVersionSent,

    this.lastSentAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'email', required: true, includeIfNull: false)
  final String email;

  @JsonKey(name: r'name', required: false, includeIfNull: false)
  final String? name;

  @JsonKey(name: r'platform', required: true, includeIfNull: false)
  final BetaTesterPlatformEnum platform;

  @JsonKey(name: r'locale', required: false, includeIfNull: false)
  final String? locale;

  @JsonKey(name: r'country', required: false, includeIfNull: false)
  final String? country;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final BetaStatus status;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'confirmed_at', required: false, includeIfNull: false)
  final DateTime? confirmedAt;

  @JsonKey(name: r'decided_at', required: false, includeIfNull: false)
  final DateTime? decidedAt;

  @JsonKey(name: r'last_version_sent', required: false, includeIfNull: false)
  final String? lastVersionSent;

  @JsonKey(name: r'last_sent_at', required: false, includeIfNull: false)
  final DateTime? lastSentAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BetaTester &&
          other.id == id &&
          other.email == email &&
          other.name == name &&
          other.platform == platform &&
          other.locale == locale &&
          other.country == country &&
          other.status == status &&
          other.createdAt == createdAt &&
          other.confirmedAt == confirmedAt &&
          other.decidedAt == decidedAt &&
          other.lastVersionSent == lastVersionSent &&
          other.lastSentAt == lastSentAt;

  @override
  int get hashCode =>
      id.hashCode +
      email.hashCode +
      name.hashCode +
      platform.hashCode +
      locale.hashCode +
      (country == null ? 0 : country.hashCode) +
      status.hashCode +
      createdAt.hashCode +
      (confirmedAt == null ? 0 : confirmedAt.hashCode) +
      (decidedAt == null ? 0 : decidedAt.hashCode) +
      (lastVersionSent == null ? 0 : lastVersionSent.hashCode) +
      (lastSentAt == null ? 0 : lastSentAt.hashCode);

  factory BetaTester.fromJson(Map<String, dynamic> json) =>
      _$BetaTesterFromJson(json);

  Map<String, dynamic> toJson() => _$BetaTesterToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum BetaTesterPlatformEnum {
  @JsonValue(r'android')
  android(r'android'),
  @JsonValue(r'ios')
  ios(r'ios');

  const BetaTesterPlatformEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

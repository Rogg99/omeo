//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_warning_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'annotator_warning.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnnotatorWarning {
  /// Returns a new [AnnotatorWarning] instance.
  AnnotatorWarning({
    required this.id,

    required this.kind,

    required this.params,

    required this.read,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final AnnotatorWarningKind kind;

  /// Chiffres de l explication (score_percent, count, reason)
  @JsonKey(name: r'params', required: true, includeIfNull: false)
  final Map<String, Object> params;

  @JsonKey(name: r'read', required: true, includeIfNull: false)
  final bool read;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnnotatorWarning &&
          other.id == id &&
          other.kind == kind &&
          other.params == params &&
          other.read == read &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      kind.hashCode +
      params.hashCode +
      read.hashCode +
      createdAt.hashCode;

  factory AnnotatorWarning.fromJson(Map<String, dynamic> json) =>
      _$AnnotatorWarningFromJson(json);

  Map<String, dynamic> toJson() => _$AnnotatorWarningToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/annotator_warning_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_annotator_detail_all_of_warnings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnnotatorDetailAllOfWarnings {
  /// Returns a new [AdminAnnotatorDetailAllOfWarnings] instance.
  AdminAnnotatorDetailAllOfWarnings({
    required this.kind,

    required this.params,

    required this.read,

    required this.createdAt,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final AnnotatorWarningKind kind;

  @JsonKey(name: r'params', required: true, includeIfNull: false)
  final Map<String, Object> params;

  @JsonKey(name: r'read', required: true, includeIfNull: false)
  final bool read;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnnotatorDetailAllOfWarnings &&
          other.kind == kind &&
          other.params == params &&
          other.read == read &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      kind.hashCode + params.hashCode + read.hashCode + createdAt.hashCode;

  factory AdminAnnotatorDetailAllOfWarnings.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminAnnotatorDetailAllOfWarningsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminAnnotatorDetailAllOfWarningsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

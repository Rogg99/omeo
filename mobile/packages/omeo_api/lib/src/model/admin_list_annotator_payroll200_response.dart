//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omeo_api/src/model/admin_payroll_row.dart';
import 'package:omeo_api/src/model/admin_payroll_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_list_annotator_payroll200_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminListAnnotatorPayroll200Response {
  /// Returns a new [AdminListAnnotatorPayroll200Response] instance.
  AdminListAnnotatorPayroll200Response({
    required this.results,

    required this.count,

    required this.page,

    required this.pageSize,

    required this.summary,
  });

  @JsonKey(name: r'results', required: true, includeIfNull: false)
  final List<AdminPayrollRow> results;

  @JsonKey(name: r'count', required: true, includeIfNull: false)
  final int count;

  @JsonKey(name: r'page', required: true, includeIfNull: false)
  final int page;

  @JsonKey(name: r'page_size', required: true, includeIfNull: false)
  final int pageSize;

  @JsonKey(name: r'summary', required: true, includeIfNull: false)
  final AdminPayrollSummary summary;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminListAnnotatorPayroll200Response &&
          other.results == results &&
          other.count == count &&
          other.page == page &&
          other.pageSize == pageSize &&
          other.summary == summary;

  @override
  int get hashCode =>
      results.hashCode +
      count.hashCode +
      page.hashCode +
      pageSize.hashCode +
      summary.hashCode;

  factory AdminListAnnotatorPayroll200Response.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminListAnnotatorPayroll200ResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminListAnnotatorPayroll200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

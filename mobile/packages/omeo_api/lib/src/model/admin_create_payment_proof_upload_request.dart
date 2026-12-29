//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_create_payment_proof_upload_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminCreatePaymentProofUploadRequest {
  /// Returns a new [AdminCreatePaymentProofUploadRequest] instance.
  AdminCreatePaymentProofUploadRequest({
    required this.contentType,

    required this.size,
  });

  @JsonKey(name: r'content_type', required: true, includeIfNull: false)
  final AdminCreatePaymentProofUploadRequestContentTypeEnum contentType;

  // minimum: 1
  // maximum: 5242880
  @JsonKey(name: r'size', required: true, includeIfNull: false)
  final int size;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminCreatePaymentProofUploadRequest &&
          other.contentType == contentType &&
          other.size == size;

  @override
  int get hashCode => contentType.hashCode + size.hashCode;

  factory AdminCreatePaymentProofUploadRequest.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminCreatePaymentProofUploadRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminCreatePaymentProofUploadRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminCreatePaymentProofUploadRequestContentTypeEnum {
  @JsonValue(r'image/jpeg')
  imageSlashJpeg(r'image/jpeg'),
  @JsonValue(r'image/png')
  imageSlashPng(r'image/png'),
  @JsonValue(r'image/webp')
  imageSlashWebp(r'image/webp');

  const AdminCreatePaymentProofUploadRequestContentTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

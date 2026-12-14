//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog_like_state.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlogLikeState {
  /// Returns a new [BlogLikeState] instance.
  BlogLikeState({required this.liked, required this.likesCount});

  @JsonKey(name: r'liked', required: true, includeIfNull: false)
  final bool liked;

  // minimum: 0
  @JsonKey(name: r'likes_count', required: true, includeIfNull: false)
  final int likesCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlogLikeState &&
          other.liked == liked &&
          other.likesCount == likesCount;

  @override
  int get hashCode => liked.hashCode + likesCount.hashCode;

  factory BlogLikeState.fromJson(Map<String, dynamic> json) =>
      _$BlogLikeStateFromJson(json);

  Map<String, dynamic> toJson() => _$BlogLikeStateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

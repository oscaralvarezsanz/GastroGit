import 'package:freezed_annotation/freezed_annotation.dart';

part 'media_ref_view.freezed.dart';

/// Immutable presentation model for an attached media asset (photo or avatar).
@freezed
class MediaRefView with _$MediaRefView {
  const factory MediaRefView({
    required String mediaId,
    String? sha256,
    int? width,
    int? height,
    String? altText,
    String? url,
    DateTime? expiresAt,
  }) = _MediaRefView;
}

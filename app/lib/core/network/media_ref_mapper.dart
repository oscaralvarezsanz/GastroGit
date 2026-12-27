import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

/// Shared bidirectional mapping for [MediaRef] DTOs and [MediaRefView] models.
extension MediaRefMapper on MediaRef {
  MediaRefView toDomain() {
    return MediaRefView(
      mediaId: mediaId,
      sha256: sha256,
      width: width,
      height: height,
      altText: altText,
      url: url,
      expiresAt: expiresAt,
    );
  }
}

extension MediaRefViewMapper on MediaRefView {
  /// Serializes only client-mutable fields (`mediaId` and trimmed non-empty
  /// `altText`) so write requests never send forged backend-authoritative fields.
  MediaRef toDto() {
    final trimmedAlt = altText?.trim();
    return MediaRef(
      mediaId: mediaId,
      altText: (trimmedAlt != null && trimmedAlt.isNotEmpty)
          ? trimmedAlt
          : null,
    );
  }
}

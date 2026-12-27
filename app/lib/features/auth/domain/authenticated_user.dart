import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';

part 'authenticated_user.freezed.dart';
part 'authenticated_user.g.dart';

MediaRefView? _mediaRefViewFromJson(Map<String, dynamic>? json) {
  if (json == null) return null;
  return MediaRefView(
    mediaId: json['mediaId'] as String,
    sha256: json['sha256'] as String?,
    width: (json['width'] as num?)?.toInt(),
    height: (json['height'] as num?)?.toInt(),
    altText: json['altText'] as String?,
    url: json['url'] as String?,
    expiresAt: json['expiresAt'] != null
        ? DateTime.parse(json['expiresAt'] as String)
        : null,
  );
}

Map<String, dynamic>? _mediaRefViewToJson(MediaRefView? ref) {
  if (ref == null) return null;
  return <String, dynamic>{
    'mediaId': ref.mediaId,
    if (ref.sha256 != null) 'sha256': ref.sha256,
    if (ref.width != null) 'width': ref.width,
    if (ref.height != null) 'height': ref.height,
    if (ref.altText != null) 'altText': ref.altText,
    if (ref.url != null) 'url': ref.url,
    if (ref.expiresAt != null) 'expiresAt': ref.expiresAt!.toIso8601String(),
  };
}

/// Represents an authenticated GastroGit chef session (ADR-014, ADR-018).
@freezed
class AuthenticatedUser with _$AuthenticatedUser {
  const factory AuthenticatedUser({
    required String id,
    required String handle,
    String? displayName,
    String? email,
    // ignore: invalid_annotation_target
    @JsonKey(fromJson: _mediaRefViewFromJson, toJson: _mediaRefViewToJson)
    MediaRefView? avatar,
    required DateTime createdAt,
  }) = _AuthenticatedUser;

  factory AuthenticatedUser.fromJson(Map<String, dynamic> json) =>
      _$AuthenticatedUserFromJson(json);
}

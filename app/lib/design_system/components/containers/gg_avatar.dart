import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';
import '../../tokens/gastro_contrast.dart';

/// Brand avatar displaying user initials on deterministic branch lane colors,
/// or an image when [imageUrl] is provided (ADR-017 §7).
class GgAvatar extends StatelessWidget {
  const GgAvatar({
    required this.name,
    required this.seed,
    super.key,
    this.size = 40.0,
    this.imageUrl,
    this.cacheKey,
  });

  /// The display name of the user.
  final String name;

  /// Deterministic seed string (e.g. user handle) for lane color selection.
  final String seed;

  /// Diameter of the avatar (typically 32, 40, or 56 dp).
  final double size;

  /// Optional remote image URL.
  final String? imageUrl;

  /// Optional stable disk-cache key (e.g. mediaId) for mobile caching.
  final String? cacheKey;

  /// Extracts up to 2 uppercase initials from [name].
  static String extractInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';

    final words = trimmed
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();

    if (words.length == 1) {
      return words.first.characters.first.toUpperCase();
    }

    final first = words.first.characters.first.toUpperCase();
    final last = words.last.characters.first.toUpperCase();
    return '$first$last';
  }

  @override
  Widget build(BuildContext context) {
    final lanes = context.tokens.lanes;
    final normalizedIndex = (seed.hashCode.abs() % lanes.length);
    final bgColor = lanes[normalizedIndex];

    // Pick text color meeting >= 4.5:1 contrast against lane background
    final cs = context.colors;
    final lightColor = cs.surface;
    final darkColor = cs.onSurface;

    final lightRatio = contrastRatio(lightColor, bgColor);
    final darkRatio = contrastRatio(darkColor, bgColor);
    final textColor = lightRatio >= darkRatio ? lightColor : darkColor;

    final fontSize = size * 0.4;
    final initials = extractInitials(name);

    final initialsContent = Center(
      child: Text(
        initials,
        style: TextStyle(
          color: textColor,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
      ),
    );

    Widget content = initialsContent;
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      if (!kIsWeb && cacheKey != null && cacheKey!.isNotEmpty) {
        content = CachedNetworkImage(
          imageUrl: imageUrl!,
          cacheKey: cacheKey,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (context, _) => initialsContent,
          errorWidget: (context, _, _) => initialsContent,
        );
      } else {
        content = Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => initialsContent,
        );
      }
    }

    return Semantics(
      label: name,
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          child: ClipOval(child: ExcludeSemantics(child: content)),
        ),
      ),
    );
  }
}

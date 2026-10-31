import 'package:freezed_annotation/freezed_annotation.dart';

part 'cursor_page.freezed.dart';

/// Generic cursor-paginated page of domain models.
@Freezed(genericArgumentFactories: true)
class CursorPage<T> with _$CursorPage<T> {
  const factory CursorPage({
    required List<T> items,
    String? nextCursor,
    required bool hasMore,
  }) = _CursorPage<T>;
}

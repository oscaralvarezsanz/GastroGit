import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/features/moderation/data/moderation_repository.dart';
import 'package:gastrogit/features/moderation/domain/data_export_archive.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'data_export_provider.g.dart';

/// Fetches the authenticated user's GDPR personal data export archive.
@riverpod
Future<DataExportArchive> dataExportArchive(Ref ref) async {
  final repo = ref.watch(moderationRepositoryProvider);
  final result = await repo.exportMyData();
  return result.when(ok: (archive) => archive, err: (failure) => throw failure);
}

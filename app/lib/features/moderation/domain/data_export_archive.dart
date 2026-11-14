import 'package:freezed_annotation/freezed_annotation.dart';

part 'data_export_archive.freezed.dart';

/// Domain model representing a user's GDPR personal data export archive.
@freezed
class DataExportArchive with _$DataExportArchive {
  const factory DataExportArchive({
    required DateTime exportedAt,
    required int recipeCount,
    required int commitCount,
    required String formattedJson,
  }) = _DataExportArchive;
}

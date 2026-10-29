import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_preferences.freezed.dart';

/// User preferences state model.
@freezed
class AppPreferences with _$AppPreferences {
  const factory AppPreferences({
    required ThemeMode themeMode,
    Locale? localeOverride,
  }) = _AppPreferences;
}

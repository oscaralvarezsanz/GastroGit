import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:widgetbook/widgetbook.dart';

final List<WidgetbookAddon<dynamic>> widgetbookAddons = [
  MaterialThemeAddon(
    themes: [
      WidgetbookTheme(
        name: 'Light',
        data: GastroTheme.light(),
      ),
      WidgetbookTheme(
        name: 'Dark',
        data: GastroTheme.dark(),
      ),
    ],
  ),
  LocalizationAddon(
    locales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
  ),
  TextScaleAddon(
    scales: [1.0, 1.3, 2.0],
    initialScale: 1.0,
  ),
  DeviceFrameAddon(
    devices: [
      Devices.ios.iPhone14Pro,
      DeviceInfo.genericPhone(
        platform: TargetPlatform.android,
        id: 'pixel_8',
        name: 'Pixel 8',
        screenSize: const Size(412, 915),
        pixelRatio: 2.625,
      ),
      Devices.ios.iPadAir4,
      DeviceInfo.genericDesktopMonitor(
        platform: TargetPlatform.macOS,
        id: 'desktop_1440_900',
        name: 'Desktop 1440×900',
        screenSize: const Size(1440, 900),
        windowPosition: const Rect.fromLTWH(0, 0, 1440, 900),
      ),
    ],
  ),
  AlignmentAddon(),
  InspectorAddon(),
];

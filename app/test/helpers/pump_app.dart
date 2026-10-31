import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';

extension GastroTesterX on WidgetTester {
  /// Pumps [widget] inside the standard GastroGit test shell with Riverpod [ProviderScope],
  /// [MaterialApp] with [AppLocalizations], the specified [theme], [locale], and [textScale].
  Future<void> pumpGastro(
    Widget widget, {
    ThemeData? theme,
    Locale? locale,
    double? textScale,
    Size? size,
    bool disableAnimations = false,
    List<Override> overrides = const [],
    bool settle = true,
  }) async {
    if (size != null) {
      view.physicalSize = size;
      view.devicePixelRatio = 1.0;
      addTearDown(() {
        view.resetPhysicalSize();
        view.resetDevicePixelRatio();
      });
    }

    final effectiveTheme = theme ?? GastroTheme.light();

    await pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: effectiveTheme,
          locale: locale ?? const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(
              size: size ?? const Size(800, 600),
              textScaler: TextScaler.linear(textScale ?? 1.0),
              disableAnimations: disableAnimations,
            ),
            child: Material(
              color: effectiveTheme.scaffoldBackgroundColor,
              child: widget,
            ),
          ),
        ),
      ),
    );

    if (settle) {
      await pumpAndSettle();
    } else {
      await pump();
    }
  }
}

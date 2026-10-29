import 'dart:async';
import 'dart:io';
import 'package:alchemist/alchemist.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final isCi = Platform.environment.containsKey('CI') ||
      const bool.fromEnvironment('CI');

  return AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      platformGoldensConfig: PlatformGoldensConfig(
        enabled: !isCi,
      ),
      ciGoldensConfig: const CiGoldensConfig(
        enabled: true,
      ),
    ),
    run: () async {
      await _loadAppFonts();
      return testMain();
    },
  );
}

Future<void> _loadAppFonts() async {
  try {
    final fraunces = FontLoader('Fraunces')
      ..addFont(rootBundle.load('assets/fonts/fraunces/Fraunces-SemiBold.ttf'));
    await fraunces.load();

    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/inter/Inter-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/inter/Inter-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/inter/Inter-SemiBold.ttf'));
    await inter.load();

    final mono = FontLoader('JetBrainsMono')
      ..addFont(
        rootBundle.load(
          'assets/fonts/jetbrains_mono/JetBrainsMono-Medium.ttf',
        ),
      );
    await mono.load();

    // MaterialSymbolsRounded
    final symbolsLoader = FontLoader('MaterialSymbolsRounded');
    final possiblePaths = [
      'assets/fonts/material_symbols/MaterialSymbolsRounded.ttf',
      'assets/fonts/MaterialSymbolsRounded.ttf',
    ];
    for (final p in possiblePaths) {
      try {
        symbolsLoader.addFont(rootBundle.load(p));
        break;
      } catch (_) {}
    }
    await symbolsLoader.load();
  } catch (e) {
    // Graceful fallback if an asset fails to load
  }
}

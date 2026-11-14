import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/app.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/errors/app_error_boundary.dart';
import 'package:gastrogit/core/errors/crash_reporter.dart';
import 'package:gastrogit/core/logging/app_logger.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/core/routing/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Registers bundled font open-source licenses with Flutter's [LicenseRegistry].
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    final frauncesLicense = await rootBundle.loadString(
      'assets/fonts/fraunces/OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['Fraunces'], frauncesLicense);

    final interLicense = await rootBundle.loadString(
      'assets/fonts/inter/OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['Inter'], interLicense);

    final jetbrainsLicense = await rootBundle.loadString(
      'assets/fonts/jetbrains_mono/OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['JetBrainsMono'], jetbrainsLicense);
  });
}

/// Bootstraps core services and mounts the root [ProviderScope] with overrides.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure path URL routing for Web
  configureAppUrlStrategy();

  // Register font licenses
  registerFontLicenses();

  // Read environment defines and fail fast if invalid
  final AppEnvironment env;
  try {
    env = AppEnvironment.fromDefines();
  } catch (error) {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: SelectableText(
                  'Configuration Error:\n\n'
                  '$error\n\n'
                  'Please launch the app with:\n'
                  'flutter run --dart-define-from-file=env/local.json',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }

  // Initialize structured logging and privacy-safe crash boundary
  AppLogger.init(env.logLevel);
  AppErrorBoundary.install(LoggingCrashReporter());

  // Initialize persistent preferences storage
  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        environmentProvider.overrideWithValue(env),
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const GastroGitApp(),
    ),
  );
}

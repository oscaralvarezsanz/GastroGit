import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_error_boundary.dart';
import 'package:gastrogit/core/errors/crash_reporter.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:logging/logging.dart';

void main() {
  group('LoggingCrashReporter', () {
    test('redacts Bearer JWTs, refresh tokens, and cookies', () async {
      final records = <LogRecord>[];
      final logger = Logger('Test.CrashReporter');
      final sub = logger.onRecord.listen(records.add);
      addTearDown(sub.cancel);

      final reporter = LoggingCrashReporter(logger: logger);
      await reporter.recordError(
        Exception(
          'Auth failed with Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.abc.def '
          'and rtk_secret123 and gastrogit_refresh_token=cookieval',
        ),
        StackTrace.fromString('at line 1 (Bearer token999)'),
        context: 'TestContext',
        fatal: true,
      );

      expect(reporter.recentReports, hasLength(1));
      final entry = reporter.recentReports.first;
      expect(entry.error, isNot(contains('eyJhbGciOi')));
      expect(entry.error, isNot(contains('rtk_secret123')));
      expect(entry.error, isNot(contains('cookieval')));
      expect(entry.error, contains('Bearer [REDACTED]'));
      expect(entry.error, contains('rtk_[REDACTED]'));
      expect(entry.error, contains('gastrogit_refresh_token=[REDACTED]'));
      expect(entry.stackTrace, isNot(contains('token999')));

      expect(records, hasLength(1));
      expect(records.first.message, isNot(contains('eyJhbGciOi')));
    });
  });

  group('AppErrorBoundary', () {
    testWidgets('renders themed fallback card when child throws during build', (
      tester,
    ) async {
      final originalOnError = FlutterError.onError;
      final originalErrorWidgetBuilder = ErrorWidget.builder;
      addTearDown(() {
        FlutterError.onError = originalOnError;
        ErrorWidget.builder = originalErrorWidgetBuilder;
      });

      final reporter = LoggingCrashReporter();
      AppErrorBoundary.install(reporter);

      await tester.pumpWidget(
        MaterialApp(
          theme: GastroTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => throw StateError('Boom during build'),
            ),
          ),
        ),
      );
      await tester.pump();

      FlutterError.onError = originalOnError;
      ErrorWidget.builder = originalErrorWidgetBuilder;

      expect(find.byType(GgFatalErrorFallback), findsOneWidget);
      expect(find.text('An unexpected error occurred.'), findsOneWidget);
      expect(reporter.recentReports, isNotEmpty);
    });
  });
}

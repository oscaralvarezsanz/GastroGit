import 'dart:collection';

import 'package:logging/logging.dart';

/// Sanitised crash/error record stored in memory for diagnostics.
class CrashReportEntry {
  const CrashReportEntry({
    required this.error,
    required this.stackTrace,
    required this.timestamp,
    this.context,
    this.fatal = false,
  });

  final String error;
  final String stackTrace;
  final DateTime timestamp;
  final String? context;
  final bool fatal;
}

/// Pluggable, zero-PII crash and error reporting interface (ADR-020 §2).
abstract interface class CrashReporter {
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? context,
    bool fatal = false,
  });
}

/// Default [CrashReporter] that redacts tokens/JWTs, logs at `Level.SEVERE`,
/// and retains the last [maxEntries] sanitised entries in a bounded ring buffer.
class LoggingCrashReporter implements CrashReporter {
  LoggingCrashReporter({this.maxEntries = 50, Logger? logger})
    : _logger = logger ?? Logger('GastroGit.CrashReporter');

  final int maxEntries;
  final Logger _logger;
  final Queue<CrashReportEntry> _buffer = Queue<CrashReportEntry>();

  static final RegExp _bearerPattern = RegExp(
    r'Bearer\s+[A-Za-z0-9\-_\.=]+',
    caseSensitive: false,
  );
  static final RegExp _jwtPattern = RegExp(
    r'eyJ[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+',
  );
  static final RegExp _refreshTokenPrefixPattern = RegExp(
    r'rtk_[A-Za-z0-9\-_]+',
  );
  static final RegExp _refreshCookiePattern = RegExp(
    r'gastrogit_refresh_token=[^;\s,&]+',
    caseSensitive: false,
  );

  /// Unmodifiable view of recent sanitised crash reports.
  List<CrashReportEntry> get recentReports => List.unmodifiable(_buffer);

  /// Redacts bearer tokens, JWTs, refresh tokens, and auth cookies from [input].
  static String redact(String input) {
    return input
        .replaceAll(_bearerPattern, 'Bearer [REDACTED]')
        .replaceAll(_jwtPattern, '[REDACTED_JWT]')
        .replaceAll(_refreshTokenPrefixPattern, 'rtk_[REDACTED]')
        .replaceAll(
          _refreshCookiePattern,
          'gastrogit_refresh_token=[REDACTED]',
        );
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? context,
    bool fatal = false,
  }) async {
    final sanitisedError = redact(error.toString());
    final sanitisedStack = redact(stackTrace.toString());
    final sanitisedContext = context != null ? redact(context) : null;

    final entry = CrashReportEntry(
      error: sanitisedError,
      stackTrace: sanitisedStack,
      timestamp: DateTime.now().toUtc(),
      context: sanitisedContext,
      fatal: fatal,
    );

    if (_buffer.length >= maxEntries) {
      _buffer.removeFirst();
    }
    _buffer.addLast(entry);

    final prefix = fatal ? 'FATAL' : 'ERROR';
    final contextSuffix = sanitisedContext != null
        ? ' [$sanitisedContext]'
        : '';
    _logger.severe('$prefix$contextSuffix: $sanitisedError\n$sanitisedStack');
  }
}

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// Structured application logger that redacts sensitive information.
class AppLogger {
  AppLogger._();

  /// Redacts sensitive information from log messages.
  static String redact(String message) {
    var sanitized = message;

    // Authorization header (Bearer token or other schemes)
    sanitized = sanitized.replaceAllMapped(
      RegExp(
        r'(Authorization:\s*)([^\s,]+(\s+[^\s,]+)?)',
        caseSensitive: false,
      ),
      (m) => '${m[1]}[REDACTED]',
    );

    // refreshToken in JSON
    sanitized = sanitized.replaceAllMapped(
      RegExp(r'("refreshToken"\s*:\s*")([^"]+)(")', caseSensitive: false),
      (m) => '${m[1]}[REDACTED]${m[3]}',
    );

    // refreshToken in URL query or key-value format
    sanitized = sanitized.replaceAllMapped(
      RegExp(r'(refreshToken[=:]\s*)([^\s&,]+)', caseSensitive: false),
      (m) => '${m[1]}[REDACTED]',
    );

    // password in JSON
    sanitized = sanitized.replaceAllMapped(
      RegExp(r'("password"\s*:\s*")([^"]+)(")', caseSensitive: false),
      (m) => '${m[1]}[REDACTED]${m[3]}',
    );

    // password in URL query or key-value format
    sanitized = sanitized.replaceAllMapped(
      RegExp(r'(password[=:]\s*)([^\s&,]+)', caseSensitive: false),
      (m) => '${m[1]}[REDACTED]',
    );

    return sanitized;
  }

  /// Initializes root logging with the given [level].
  ///
  /// Logs are only output in debug builds ([isDebug] == true).
  /// In non-debug builds, listeners are detached to eliminate logging overhead.
  static void init(
    Level level, {
    bool isDebug = kDebugMode,
    void Function(String message)? printer,
  }) {
    Logger.root.level = level;
    Logger.root.clearListeners();

    if (!isDebug) {
      return;
    }

    Logger.root.onRecord.listen((record) {
      final sanitizedMessage = redact(record.message);
      final buffer = StringBuffer(
        '[${record.time.toIso8601String()}] [${record.level.name}] ${record.loggerName}: $sanitizedMessage',
      );

      if (record.error != null) {
        buffer.write('\nError: ${redact(record.error.toString())}');
      }
      if (record.stackTrace != null) {
        buffer.write('\n${record.stackTrace}');
      }

      final output = buffer.toString();
      if (printer != null) {
        printer(output);
      } else {
        debugPrint(output);
      }
    });
  }
}

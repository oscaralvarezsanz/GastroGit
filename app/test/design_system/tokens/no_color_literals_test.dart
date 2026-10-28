import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'No Color(0x...) or Colors.* literals outside lib/design_system/tokens/',
    () {
      // Resolve lib/ directory relative to project root or current working dir
      final libDir = Directory('lib');
      expect(libDir.existsSync(), isTrue, reason: 'lib directory must exist');

      final dartFiles = libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));

      final violations = <String>[];

      final colorLiteralRegex = RegExp(
        r'\bColor\s*\(\s*0x',
        caseSensitive: false,
      );
      final materialColorsRegex = RegExp(r'\bColors\.([a-zA-Z0-9_]+)');

      for (final file in dartFiles) {
        final normalizedPath = file.path.replaceAll(r'\', '/');

        // Exclude tokens directory and generated code
        if (normalizedPath.contains('lib/design_system/tokens/') ||
            normalizedPath.contains('lib/core/l10n/gen/') ||
            normalizedPath.endsWith('.g.dart') ||
            normalizedPath.endsWith('.freezed.dart')) {
          continue;
        }

        final lines = file.readAsLinesSync();
        for (int i = 0; i < lines.length; i++) {
          final line = lines[i];

          // Strip single-line comments
          final codePart = line.split('//').first;

          // Check for Color(0x...)
          if (colorLiteralRegex.hasMatch(codePart)) {
            violations.add(
              '${file.path}:${i + 1}: Found Color(0x...) literal: "$line"',
            );
          }

          // Check for Colors.<something> other than Colors.transparent
          final matches = materialColorsRegex.allMatches(codePart);
          for (final match in matches) {
            final colorName = match.group(1);
            if (colorName != 'transparent') {
              violations.add(
                '${file.path}:${i + 1}: Found disallowed Colors.$colorName: "$line"',
              );
            }
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Colours must live only in tokens classes. Found violations:\n${violations.join('\n')}',
      );
    },
  );
}

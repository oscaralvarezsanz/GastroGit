import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Architecture Import Rules (ADR-018 §1)', () {
    final libDir = Directory('lib');

    test('lib directory exists', () {
      expect(
        libDir.existsSync(),
        isTrue,
        reason: 'Test must run from app/ directory',
      );
    });

    test(
      'lib/design_system never imports core/network, core/routing, or features',
      () {
        final designSystemDir = Directory(p.join('lib', 'design_system'));
        if (!designSystemDir.existsSync()) return;

        final violations = <String>[];
        final dartFiles = designSystemDir
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) =>
                  f.path.endsWith('.dart') &&
                  !f.path.endsWith('.g.dart') &&
                  !f.path.endsWith('.freezed.dart'),
            );

        final forbiddenPatterns = [
          RegExp(r'''import\s+['"]package:gastrogit/core/network/'''),
          RegExp(r'''import\s+['"]package:gastrogit/core/routing/'''),
          RegExp(r'''import\s+['"]package:gastrogit/features/'''),
        ];

        for (final file in dartFiles) {
          final lines = file.readAsLinesSync();
          for (var i = 0; i < lines.length; i++) {
            final line = lines[i];
            for (final pattern in forbiddenPatterns) {
              if (pattern.hasMatch(line)) {
                violations.add('${file.path}:${i + 1} -> $line');
              }
            }

            // Also check relative imports
            final relativeImportMatch = RegExp(
              r'''import\s+['"]([^'"]+)['"]''',
            ).firstMatch(line);
            if (relativeImportMatch != null) {
              final uri = relativeImportMatch.group(1)!;
              if (!uri.startsWith('package:') && !uri.startsWith('dart:')) {
                final resolvedPath = p.normalize(
                  p.join(p.dirname(file.path), uri),
                );
                final normalized = resolvedPath.replaceAll(r'\', '/');
                if (normalized.contains('core/network/') ||
                    normalized.contains('core/routing/') ||
                    normalized.contains('features/')) {
                  violations.add(
                    '${file.path}:${i + 1} -> relative import $uri resolves to $normalized',
                  );
                }
              }
            }
          }
        }

        expect(
          violations,
          isEmpty,
          reason:
              'design_system must not depend on core/network, core/routing or features:\n${violations.join('\n')}',
        );
      },
    );

    test('features/<a> never imports features/<b>/data', () {
      final featuresDir = Directory(p.join('lib', 'features'));
      if (!featuresDir.existsSync()) return;

      final violations = <String>[];
      final dartFiles = featuresDir
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) =>
                f.path.endsWith('.dart') &&
                !f.path.endsWith('.g.dart') &&
                !f.path.endsWith('.freezed.dart'),
          );

      for (final file in dartFiles) {
        final relToFeatures = p
            .relative(file.path, from: featuresDir.path)
            .replaceAll(r'\', '/');
        final currentFeature = relToFeatures.split('/').first;

        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          final importMatch = RegExp(
            r'''import\s+['"]([^'"]+)['"]''',
          ).firstMatch(line);
          if (importMatch == null) continue;

          final uri = importMatch.group(1)!;
          if (uri.startsWith('package:gastrogit/features/')) {
            final segments = uri
                .replaceFirst('package:gastrogit/features/', '')
                .split('/');
            if (segments.length >= 2) {
              final targetFeature = segments[0];
              final targetLayer = segments[1];
              if (targetFeature != currentFeature && targetLayer == 'data') {
                violations.add(
                  '${file.path}:${i + 1} -> imports foreign data layer: $uri',
                );
              }
            }
          } else if (!uri.startsWith('package:') && !uri.startsWith('dart:')) {
            final resolved = p
                .normalize(p.join(p.dirname(file.path), uri))
                .replaceAll(r'\', '/');
            final match = RegExp(
              r'lib/features/([^/]+)/data/',
            ).firstMatch(resolved);
            if (match != null) {
              final targetFeature = match.group(1);
              if (targetFeature != currentFeature) {
                violations.add(
                  '${file.path}:${i + 1} -> relative import to foreign data layer: $resolved',
                );
              }
            }
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'A feature must never import another feature data layer:\n${violations.join('\n')}',
      );
    });

    test(
      'only lib/core/network and lib/features/*/data may import package:gastrogit_api',
      () {
        final violations = <String>[];
        final dartFiles = libDir
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) =>
                  f.path.endsWith('.dart') &&
                  !f.path.endsWith('.g.dart') &&
                  !f.path.endsWith('.freezed.dart'),
            );

        for (final file in dartFiles) {
          final normalizedPath = p
              .relative(file.path, from: libDir.path)
              .replaceAll(r'\', '/');

          final isAllowedPath =
              normalizedPath.startsWith('core/network/') ||
              RegExp(r'^features/[^/]+/data/').hasMatch(normalizedPath);

          if (!isAllowedPath) {
            final lines = file.readAsLinesSync();
            for (var i = 0; i < lines.length; i++) {
              final line = lines[i];
              if (line.contains('package:gastrogit_api')) {
                violations.add(
                  '${file.path}:${i + 1} -> forbidden import of gastrogit_api: $line',
                );
              }
            }
          }
        }

        expect(
          violations,
          isEmpty,
          reason:
              'gastrogit_api must only be imported in lib/core/network and lib/features/*/data:\n${violations.join('\n')}',
        );
      },
    );
  });
}

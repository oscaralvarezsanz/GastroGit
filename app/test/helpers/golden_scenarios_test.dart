import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'golden_scenarios.dart';

void main() {
  test('GoldenScenario supports child widget and builder', () {
    final direct = GoldenScenario(
      name: 'Direct Child',
      child: const Text('Child Content'),
    );
    expect(direct.name, 'Direct Child');

    final dynamicScenario = GoldenScenario.builder(
      name: 'Dynamic',
      builder: (context) => const Text('Dynamic Content'),
    );
    expect(dynamicScenario.name, 'Dynamic');
  });
}

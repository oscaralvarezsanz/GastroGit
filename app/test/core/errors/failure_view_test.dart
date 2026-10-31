import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/errors/failure_view.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppFailureViewExt', () {
    testWidgets(
      'maps NotFoundFailure to GgErrorState with notFound illustration',
      (tester) async {
        late GgErrorState errorState;

        await tester.pumpGastro(
          Builder(
            builder: (context) {
              errorState = const NotFoundFailure(
                'Recipe missing',
              ).toErrorState(context: context);
              return errorState;
            },
          ),
        );

        expect(errorState.illustration, GgIllustrationType.notFound);
        expect(errorState.message, contains('Recipe missing'));
        expect(find.byType(GgErrorState), findsOneWidget);
      },
    );

    testWidgets(
      'maps NetworkFailure to GgErrorState with offline illustration',
      (tester) async {
        late GgErrorState errorState;

        await tester.pumpGastro(
          Builder(
            builder: (context) {
              errorState = const NetworkFailure().toErrorState(
                context: context,
              );
              return errorState;
            },
          ),
        );

        expect(errorState.illustration, GgIllustrationType.offline);
        expect(find.byType(GgErrorState), findsOneWidget);
      },
    );

    testWidgets(
      'maps ValidationFailure to GgErrorState with field errors in message',
      (tester) async {
        late GgErrorState errorState;

        await tester.pumpGastro(
          Builder(
            builder: (context) {
              errorState = const ValidationFailure([
                FieldErrorInfo(field: 'name', message: 'Name is required'),
                FieldErrorInfo(field: 'servings', message: 'Must be positive'),
              ]).toErrorState(context: context, compact: true);
              return errorState;
            },
          ),
        );

        expect(errorState.compact, isTrue);
        expect(errorState.message, contains('Name: Name is required'));
        expect(errorState.message, contains('Servings: Must be positive'));
      },
    );
  });
}

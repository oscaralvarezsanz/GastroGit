import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/domain/gastro_network_image.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/domain/photo_lightbox.dart';
import 'package:gastrogit/design_system/domain/photo_picker_tile.dart';
import 'package:gastrogit/design_system/domain/photo_source_sheet.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('PhotoPickerTile', () {
    testWidgets('renders empty state and calls onPickTap', (tester) async {
      var pickCount = 0;

      await tester.pumpGastro(
        Padding(
          padding: const EdgeInsets.all(16),
          child: PhotoPickerTile(onPickTap: () => pickCount++),
        ),
      );

      expect(find.text('Add photo'), findsOneWidget);
      await tester.tap(find.text('Add photo'));
      await tester.pump();
      expect(pickCount, 1);
    });

    testWidgets('uses custom emptyLabel when provided', (tester) async {
      await tester.pumpGastro(
        PhotoPickerTile(emptyLabel: 'Upload cover photo', onPickTap: () {}),
      );

      expect(find.text('Upload cover photo'), findsOneWidget);
    });

    testWidgets('renders determinate and indeterminate upload progress', (
      tester,
    ) async {
      await tester.pumpGastro(
        PhotoPickerTile(
          isUploading: true,
          uploadProgress: 0.45,
          onPickTap: () {},
        ),
      );

      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(0.45, 0.001));
      expect(find.text('Uploading… 45%'), findsOneWidget);

      await tester.pumpGastro(
        PhotoPickerTile(isUploading: true, onPickTap: () {}),
        disableAnimations: true,
        settle: false,
      );

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Uploading photo…'), findsOneWidget);
    });

    testWidgets(
      'renders preview, caption field with maxLength 200, replace and remove buttons',
      (tester) async {
        var pickCount = 0;
        var removeCount = 0;
        String? updatedAlt;

        const media = MediaRefView(mediaId: 'm1', altText: 'Initial caption');

        await tester.pumpGastro(
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: PhotoPickerTile(
                media: media,
                onPickTap: () => pickCount++,
                onRemoveTap: () => removeCount++,
                onAltTextChanged: (value) => updatedAlt = value,
              ),
            ),
          ),
        );

        expect(find.byType(GastroNetworkImage), findsOneWidget);
        expect(find.text('Replace photo'), findsOneWidget);
        expect(find.byTooltip('Remove photo'), findsOneWidget);

        final field = tester.widget<GgTextField>(find.byType(GgTextField));
        expect(field.maxLength, 200);

        await tester.tap(find.text('Replace photo'));
        await tester.pump();
        expect(pickCount, 1);

        await tester.tap(find.byTooltip('Remove photo'));
        await tester.pump();
        expect(removeCount, 1);

        await tester.enterText(find.byType(TextField), 'Freshly grated|cheese');
        await tester.pump();
        expect(updatedAlt, 'Freshly grated|cheese');
        expect(
          find.text("Character '|' is not allowed in captions"),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'shows validation error when initial altText exceeds 200 chars',
      (tester) async {
        final tooLong = 'a' * 201;
        final media = MediaRefView(mediaId: 'm-long', altText: tooLong);

        await tester.pumpGastro(
          SingleChildScrollView(
            child: PhotoPickerTile(media: media, onPickTap: () {}),
          ),
        );

        expect(
          find.text('Caption must be 200 characters or fewer'),
          findsOneWidget,
        );
      },
    );

    testWidgets('omits caption field when showAltTextField is false', (
      tester,
    ) async {
      const media = MediaRefView(mediaId: 'm-avatar');

      await tester.pumpGastro(
        PhotoPickerTile(
          media: media,
          showAltTextField: false,
          onPickTap: () {},
          onRemoveTap: () {},
        ),
      );

      expect(find.byType(GastroNetworkImage), findsOneWidget);
      expect(find.byType(GgTextField), findsNothing);
    });

    testWidgets('renders error state with one-tap retry button', (
      tester,
    ) async {
      var retryCount = 0;

      await tester.pumpGastro(
        Padding(
          padding: const EdgeInsets.all(16),
          child: PhotoPickerTile(
            errorMessage: 'Upload failed. Please try again.',
            onPickTap: () {},
            onRetryTap: () => retryCount++,
          ),
        ),
      );

      expect(find.text('Upload failed. Please try again.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(retryCount, 1);
    });
  });

  group('PhotoLightbox', () {
    testWidgets(
      'opens full-screen InteractiveViewer with caption and closes cleanly',
      (tester) async {
        const media = MediaRefView(
          mediaId: 'm-lightbox',
          altText: 'Saffron risotto closeup',
        );

        await tester.pumpGastro(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => PhotoLightbox.show(context, media: media),
              child: const Text('Open'),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(InteractiveViewer), findsOneWidget);
        expect(find.text('Saffron risotto closeup'), findsOneWidget);
        expect(find.byTooltip('Close photo'), findsOneWidget);

        await tester.tap(find.byTooltip('Close photo'));
        await tester.pumpAndSettle();

        expect(find.byType(InteractiveViewer), findsNothing);
      },
    );
  });

  group('showPhotoSourceSheet', () {
    testWidgets('shows camera, gallery and optional remove on mobile', (
      tester,
    ) async {
      PhotoSourceChoice? result;

      await tester.pumpGastro(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showPhotoSourceSheet(
                context,
                showRemove: true,
                isWeb: false,
              );
            },
            child: const Text('Pick'),
          ),
        ),
      );

      await tester.tap(find.text('Pick'));
      await tester.pumpAndSettle();

      expect(find.text('Take photo'), findsOneWidget);
      expect(find.text('Choose from gallery'), findsOneWidget);
      expect(find.text('Remove photo'), findsOneWidget);

      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();
      expect(result, PhotoSourceChoice.camera);
    });

    testWidgets('shows choose photo option on web without camera option', (
      tester,
    ) async {
      PhotoSourceChoice? result;

      await tester.pumpGastro(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showPhotoSourceSheet(
                context,
                showRemove: false,
                isWeb: true,
              );
            },
            child: const Text('Pick'),
          ),
        ),
      );

      await tester.tap(find.text('Pick'));
      await tester.pumpAndSettle();

      expect(find.text('Take photo'), findsNothing);
      expect(find.text('Choose photo'), findsOneWidget);
      expect(find.text('Remove photo'), findsNothing);

      await tester.tap(find.text('Choose photo'));
      await tester.pumpAndSettle();
      expect(result, PhotoSourceChoice.gallery);
    });
  });
}

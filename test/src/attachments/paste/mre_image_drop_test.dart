import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

import '../../../support/images.dart';

void main() {
  group('Image drag and drop', () {
    testWidgets(
      'accepts dragged MREPastedImage and Uint8List into attachments',
      (tester) async {
        final attachments = MREAttachmentsController();
        addTearDown(attachments.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  Draggable<MREPastedImage>(
                    data: png(),
                    feedback: const SizedBox(width: 24, height: 24),
                    child: const Text('Drag image'),
                  ),
                  Draggable<Uint8List>(
                    data: otherPngBytes(),
                    feedback: const SizedBox(width: 24, height: 24),
                    child: const Text('Drag bytes'),
                  ),
                  MRETextField(
                    labelText: 'Drop here',
                    imagePaste: MREImageAttachmentPaste(
                      controller: attachments,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        final targetCenter = tester.getCenter(find.byType(MRETextField));
        await tester.drag(
          find.text('Drag image'),
          targetCenter - tester.getCenter(find.text('Drag image')),
        );
        await tester.pumpAndSettle();
        expect(attachments.count, 1);

        await tester.drag(
          find.text('Drag bytes'),
          targetCenter - tester.getCenter(find.text('Drag bytes')),
        );
        await tester.pumpAndSettle();
        expect(attachments.count, 2);
      },
    );

    testWidgets('ignores dropped images when enableDrop is false or readOnly', (
      tester,
    ) async {
      final attachments = MREAttachmentsController();
      addTearDown(attachments.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Draggable<MREPastedImage>(
                  data: png(),
                  feedback: const SizedBox(width: 24, height: 24),
                  child: const Text('Drag image'),
                ),
                MRETextField(
                  labelText: 'No drop',
                  imagePaste: MREImageAttachmentPaste(
                    controller: attachments,
                    enableDrop: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final targetCenter = tester.getCenter(find.byType(MRETextField));
      await tester.drag(
        find.text('Drag image'),
        targetCenter - tester.getCenter(find.text('Drag image')),
      );
      await tester.pumpAndSettle();
      expect(attachments.count, 0);
    });
  });
}

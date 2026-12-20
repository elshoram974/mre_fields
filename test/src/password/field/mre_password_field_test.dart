import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = 400,
  double textScale = 1.0,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 800),
          textScaler: TextScaler.linear(textScale),
        ),
        child: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: SizedBox(
              width: width,
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('MREPasswordField & MREPasswordFormField', () {
    testWidgets('toggles visibility cleanly alongside clear button', (
      tester,
    ) async {
      var lastObscured = true;
      await _pump(
        tester,
        MREPasswordField(
          labelText: 'Password',
          showClearButton: true,
          onVisibilityChanged: (obscured) => lastObscured = obscured,
        ),
      );

      await tester.enterText(find.byType(TextField), 'Secret123!');
      await tester.pump();

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isTrue,
      );
      expect(find.byType(MREFieldClearButton), findsOneWidget);
      expect(find.byType(MREPasswordVisibilityButton), findsOneWidget);

      await tester.tap(find.byType(MREPasswordVisibilityButton));
      await tester.pump();

      expect(lastObscured, isFalse);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isFalse,
      );
    });

    testWidgets('locks LTR text direction inside RTL interfaces by default', (
      tester,
    ) async {
      await _pump(
        tester,
        const MREPasswordField(initialValue: 'Pass123'),
        direction: TextDirection.rtl,
      );

      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.textDirection, TextDirection.ltr);
    });

    testWidgets(
      'shows Caps Lock warning when Caps Lock is toggled while focused',
      (tester) async {
        await _pump(
          tester,
          const MREPasswordField(labelText: 'Password', autofocus: true),
        );
        await tester.pump();

        await tester.sendKeyDownEvent(LogicalKeyboardKey.capsLock);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.capsLock);
        await tester.pump();

        if (HardwareKeyboard.instance.lockModesEnabled.contains(
          KeyboardLockMode.capsLock,
        )) {
          expect(
            find.text(const MREFieldsStrings().capsLockActive),
            findsOneWidget,
          );
          // Clean up Caps Lock state for subsequent tests.
          await tester.sendKeyDownEvent(LogicalKeyboardKey.capsLock);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.capsLock);
          await tester.pump();
        }
      },
    );

    testWidgets('validates required and minLength, saves and resets', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      String? saved;

      await _pump(
        tester,
        Form(
          key: formKey,
          child: MREPasswordFormField(
            required: true,
            minLength: 8,
            onSaved: (value) => saved = value,
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(
        find.text(const MREFieldsStrings().validation.requiredField),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'short');
      await tester.pump();
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(
        find.text(const MREFieldsStrings().passwordTooShort),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'longEnough12');
      await tester.pump();
      expect(formKey.currentState!.validate(), isTrue);
      formKey.currentState!.save();
      expect(saved, 'longEnough12');

      formKey.currentState!.reset();
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    for (final width in [320.0, 420.0, 1024.0]) {
      for (final dir in [TextDirection.ltr, TextDirection.rtl]) {
        testWidgets(
          'renders without overflow at $width wide, scale 1.3, $dir',
          (tester) async {
            await _pump(
              tester,
              const MREPasswordField(
                initialValue: 'SecretPassword123',
                labelText: 'Password',
                showClearButton: true,
              ),
              direction: dir,
              width: width,
              textScale: 1.3,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}

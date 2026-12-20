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
  group('mreNormalizeOtpInput', () {
    test(
      'normalizes Arabic/Persian digits, strips separators, and caps length',
      () {
        expect(mreNormalizeOtpInput('١٢٣ - ٤٥٦ ٧٨', length: 6), '123456');
        expect(
          mreNormalizeOtpInput(
            'ab-12-cd',
            length: 6,
            mode: MREOtpMode.alphanumeric,
          ),
          'AB12CD',
        );
      },
    );
  });

  group('MREOtpField & MREOtpFormField', () {
    testWidgets(
      'pastes full Arabic code, fires onCompleted once, and lays out LTR in RTL',
      (tester) async {
        final completed = <String>[];
        final controller = TextEditingController();
        addTearDown(controller.dispose);

        await _pump(
          tester,
          MREOtpField(
            controller: controller,
            length: 6,
            labelText: 'كود التحقق',
            onCompleted: completed.add,
          ),
          direction: TextDirection.rtl,
        );

        await tester.enterText(find.byType(TextField), '١٢٣ - ٤٥٦');
        await tester.pump();

        expect(controller.text, '123456');
        expect(completed, ['123456']);

        // Verify first cell ('1') is to the left of last cell ('6') even in RTL UI.
        final firstX = tester.getTopLeft(find.text('1')).dx;
        final lastX = tester.getTopLeft(find.text('6')).dx;
        expect(firstX, lessThan(lastX));
      },
    );

    testWidgets(
      'validates empty/incomplete codes, obscures characters, saves and resets',
      (tester) async {
        final formKey = GlobalKey<FormState>();
        String? saved;

        await _pump(
          tester,
          Form(
            key: formKey,
            child: MREOtpFormField(
              required: true,
              length: 4,
              obscureText: true,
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

        await tester.enterText(find.byType(TextField), '12');
        await tester.pump();
        expect(formKey.currentState!.validate(), isFalse);
        await tester.pump();
        expect(
          find.text(const MREFieldsStrings().otpIncomplete),
          findsOneWidget,
        );
        expect(find.text('•'), findsNWidgets(2));

        await tester.enterText(find.byType(TextField), '1234');
        await tester.pump();
        expect(formKey.currentState!.validate(), isTrue);
        formKey.currentState!.save();
        expect(saved, '1234');

        formKey.currentState!.reset();
        await tester.pump();
        expect(find.text('•'), findsNothing);
      },
    );

    for (final width in [260.0, 320.0, 1024.0]) {
      for (final dir in [TextDirection.ltr, TextDirection.rtl]) {
        testWidgets(
          'renders 8 cells without overflow at $width wide, scale 1.3, $dir',
          (tester) async {
            await _pump(
              tester,
              const MREOtpField(length: 8, initialValue: '12345678'),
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

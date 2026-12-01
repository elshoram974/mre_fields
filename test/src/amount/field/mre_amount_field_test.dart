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
  group('MREAmountValue', () {
    test(
      'parses Arabic-Indic, Persian, grouped input and computes minorUnits',
      () {
        final parsed = MREAmountValue.parse('١٬٢٥٠٫٧٥');
        expect(parsed.isValid, isTrue);
        expect(parsed.rawText, '1250.75');
        expect(parsed.value, 1250.75);
        expect(parsed.minorUnits(), BigInt.from(125075));
        expect(parsed.format(decimalDigits: 2, padDecimals: true), '1,250.75');

        final kwd = MREAmountValue.parse('12.345', decimalDigits: 3);
        expect(kwd.isValid, isTrue);
        expect(kwd.minorUnits(decimalDigits: 3), BigInt.from(12345));
      },
    );

    test('reports structured errors for empty, negative, zero, bounds and decimals', () {
      expect(MREAmountValue.parse('').error, MREAmountError.empty);
      expect(MREAmountValue.parse('abc').error, MREAmountError.invalid);
      expect(
        MREAmountValue.parse('-5', allowNegative: false).error,
        MREAmountError.negativeNotAllowed,
      );
      expect(MREAmountValue.parse('-5', allowNegative: true).isValid, isTrue);
      expect(
        MREAmountValue.parse('0', allowZero: false).error,
        MREAmountError.zeroNotAllowed,
      );
      expect(
        MREAmountValue.parse('5', min: 10).error,
        MREAmountError.belowMinimum,
      );
      expect(
        MREAmountValue.parse('500', max: 100).error,
        MREAmountError.aboveMaximum,
      );
      expect(
        MREAmountValue.parse('1.234', decimalDigits: 2).error,
        MREAmountError.tooManyDecimals,
      );
    });
  });

  group('MREAmountInputFormatter', () {
    test(
      'groups thousands, caps decimals, and handles group-separator backspace',
      () {
        const formatter = MREAmountInputFormatter(decimalDigits: 2);
        final grouped = formatter.formatEditUpdate(
          const TextEditingValue(
            text: '123',
            selection: TextSelection.collapsed(offset: 3),
          ),
          const TextEditingValue(
            text: '1234',
            selection: TextSelection.collapsed(offset: 4),
          ),
        );
        expect(grouped.text, '1,234');
        expect(grouped.selection.extentOffset, 5);

        // Backspace right after the comma in '1,234' -> '1234' at offset 1
        final backspaced = formatter.formatEditUpdate(
          grouped,
          const TextEditingValue(
            text: '1234',
            selection: TextSelection.collapsed(offset: 1),
          ),
        );
        expect(backspaced.text, '234');
        expect(backspaced.selection.extentOffset, 0);

        final capped = formatter.formatEditUpdate(
          TextEditingValue.empty,
          const TextEditingValue(
            text: '١٢٣٤٫٥٦٧٨',
            selection: TextSelection.collapsed(offset: 9),
          ),
        );
        expect(capped.text, '1,234.56');
      },
    );
  });

  group('MREAmountField & MREAmountFormField', () {
    testWidgets('formats input live, validates bounds, saves and resets', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      MREAmountValue? saved;

      await _pump(
        tester,
        Form(
          key: formKey,
          child: MREAmountFormField(
            initialValue: 1500.5,
            labelText: 'Amount',
            currencyPrefix: r'$',
            allowZero: false,
            min: 100,
            max: 10000,
            onSaved: (value) => saved = value,
          ),
        ),
      );

      expect(find.text('1,500.5'), findsOneWidget);
      expect(formKey.currentState!.validate(), isTrue);

      await tester.enterText(find.byType(TextField), '50');
      await tester.pump();
      expect(formKey.currentState!.validate(), isFalse);
      expect(
        find.text(const MREFieldsStrings().amountBelowMinimum),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), '٢٥٠٠٫٢٥');
      await tester.pump();
      expect(find.text('2,500.25'), findsOneWidget);
      expect(formKey.currentState!.validate(), isTrue);
      formKey.currentState!.save();
      expect(saved?.minorUnits(), BigInt.from(250025));

      formKey.currentState!.reset();
      await tester.pump();
      expect(find.text('1,500.5'), findsOneWidget);
    });

    for (final width in [320.0, 420.0, 1024.0]) {
      for (final dir in [TextDirection.ltr, TextDirection.rtl]) {
        testWidgets(
          'renders without overflow at $width wide, text scale 1.3, $dir',
          (tester) async {
            await _pump(
              tester,
              const MREAmountField(
                initialValue: 987654.32,
                labelText: 'Total',
                currencySuffix: ' EGP',
                showClearButton: true,
              ),
              direction: dir,
              width: width,
              textScale: 1.3,
            );

            final editable = tester.widget<EditableText>(
              find.byType(EditableText),
            );
            expect(editable.textDirection, TextDirection.ltr);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}

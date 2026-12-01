import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

final _egypt = MRECountries.byIsoCode('EG')!;
final _us = MRECountries.byIsoCode('US')!;
final _saudi = MRECountries.byIsoCode('SA')!;

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  group('MRECountry.exampleNumber', () {
    test(
      'returns formatted and raw mobile/fixedLine examples across regions',
      () {
        final egFormatted = _egypt.exampleNumber();
        final egRaw = _egypt.exampleNumber(formatted: false);
        final usFormatted = _us.exampleNumber();
        final egFixed = _egypt.exampleNumber(type: MREPhoneType.fixedLine);

        expect(egFormatted, isNotNull);
        expect(egFormatted, contains(' '));
        expect(egRaw, isNotNull);
        expect(egRaw, isNot(contains(' ')));
        expect(usFormatted, isNotNull);
        expect(egFixed, isNotNull);
      },
    );
  });

  group('MREPhoneType and allowedTypes', () {
    test('detects mobile and fixedLine types and enforces allowedTypes', () {
      final mobileExample = _egypt.exampleNumber(
        type: MREPhoneType.mobile,
        formatted: false,
      )!;
      final fixedExample = _egypt.exampleNumber(
        type: MREPhoneType.fixedLine,
        formatted: false,
      )!;

      final mobile = MREPhoneNumber.national(
        _egypt,
        mobileExample,
        allowedTypes: const {MREPhoneType.mobile},
      );
      expect(mobile.isValid, isTrue);
      expect(mobile.types, contains(MREPhoneType.mobile));

      final rejectedFixed = MREPhoneNumber.national(
        _egypt,
        fixedExample,
        allowedTypes: const {MREPhoneType.mobile},
      );
      expect(rejectedFixed.isValid, isFalse);
      expect(rejectedFixed.error, MREPhoneError.typeNotAllowed);

      final acceptedFixed = MREPhoneNumber.parse(
        '+20$fixedExample',
        allowedTypes: const {MREPhoneType.fixedLine},
      );
      expect(acceptedFixed.isValid, isTrue);
      expect(acceptedFixed.types, contains(MREPhoneType.fixedLine));
      expect(acceptedFixed.nsnFormatted, isNotEmpty);
    });

    test('MREPhoneValidators.valid rejects disallowed number types', () {
      final fixedExample = _egypt.exampleNumber(
        type: MREPhoneType.fixedLine,
        formatted: false,
      )!;
      final validator = MREPhoneValidators.valid(
        country: _egypt,
        allowedTypes: const {MREPhoneType.mobile},
      );

      expect(
        validator(fixedExample),
        const MREFieldsStrings().phoneTypeNotAllowed,
      );
    });
  });

  group('MREPhoneAsYouTypeFormatter', () {
    test('groups digits as typed and handles separator backspace cleanly', () {
      const formatter = MREPhoneAsYouTypeFormatter(country: null);
      expect(
        formatter
            .formatEditUpdate(
              TextEditingValue.empty,
              const TextEditingValue(text: '1012345678'),
            )
            .text,
        '1012345678',
      );

      final egFormatter = MREPhoneAsYouTypeFormatter(country: _egypt);
      final typed = egFormatter.formatEditUpdate(
        const TextEditingValue(
          text: '10',
          selection: TextSelection.collapsed(offset: 2),
        ),
        const TextEditingValue(
          text: '101',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      expect(typed.text, '10 1');
      expect(typed.selection.extentOffset, 4);

      // User presses Backspace right after the space in '10 1' -> '101' at offset 2
      final backspaced = egFormatter.formatEditUpdate(
        typed,
        const TextEditingValue(
          text: '101',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );
      expect(backspaced.text, '11');
      expect(backspaced.selection.extentOffset, 1);
    });
  });

  group('MREPhoneField & MREPhoneFormField enhancements', () {
    testWidgets(
      'useCountryExampleHint updates dynamically when country changes',
      (tester) async {
        final controller = MREPhoneController(country: _egypt);
        addTearDown(controller.dispose);

        await _pump(
          tester,
          MREPhoneField(controller: controller, useCountryExampleHint: true),
        );

        final egHint = _egypt.exampleNumber()!;
        expect(find.text(egHint), findsOneWidget);

        controller.country = _saudi;
        await tester.pump();

        final saHint = _saudi.exampleNumber()!;
        expect(find.text(saHint), findsOneWidget);
      },
    );

    testWidgets('explicit hintText wins over useCountryExampleHint', (
      tester,
    ) async {
      await _pump(
        tester,
        MREPhoneField(
          initialCountry: _egypt,
          hintText: 'Custom hint',
          useCountryExampleHint: true,
        ),
      );

      expect(find.text('Custom hint'), findsOneWidget);
      expect(find.text(_egypt.exampleNumber()!), findsNothing);
    });

    testWidgets(
      'formatAsYouType groups typed and pasted digits and validates',
      (tester) async {
        final controller = MREPhoneController(country: _egypt);
        final formKey = GlobalKey<FormState>();
        addTearDown(controller.dispose);

        await _pump(
          tester,
          Form(
            key: formKey,
            child: MREPhoneFormField(
              controller: controller,
              formatAsYouType: true,
              allowedTypes: const {MREPhoneType.mobile},
            ),
          ),
        );

        await tester.enterText(find.byType(TextField), '1012345678');
        await tester.pump();

        expect(controller.text.text, '10 12345678');
        expect(formKey.currentState!.validate(), isTrue);
        expect(controller.number().e164, '+201012345678');

        final fixedExample = _egypt.exampleNumber(
          type: MREPhoneType.fixedLine,
          formatted: false,
        )!;
        await tester.enterText(find.byType(TextField), fixedExample);
        await tester.pump();

        expect(formKey.currentState!.validate(), isFalse);
        expect(
          find.text(const MREFieldsStrings().phoneTypeNotAllowed),
          findsOneWidget,
        );
      },
    );
  });
}

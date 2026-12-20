import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
}

void main() {
  group('MREValidators', () {
    test('required trims whitespace by default', () {
      final check = MREValidators.required();
      expect(check(null), isNotNull);
      expect(check('   '), isNotNull);
      expect(check('Cairo'), isNull);
      expect(MREValidators.required(trim: false)('   '), isNull);
    });

    test('email validates syntax and skips empty when required is false', () {
      final check = MREValidators.email(required: false);
      expect(check(''), isNull);
      expect(
        MREValidators.email(required: true)(''),
        const MREValidationStrings().requiredField,
      );
      expect(check('user@mrecode.net'), isNull);
      expect(check('first.last+tag@sub.example.co.uk'), isNull);
      expect(check('not-an-email'), isNotNull);
      expect(check('missing@tld'), isNotNull);
    });

    test('url validates http/https and requireHttps', () {
      final anyUrl = MREValidators.url(required: false);
      final httpsOnly = MREValidators.url(requireHttps: true);

      expect(anyUrl(''), isNull);
      expect(anyUrl('https://pub.dev/packages/mre_fields'), isNull);
      expect(anyUrl('http://example.com'), isNull);
      expect(anyUrl('ftp://example.com'), isNotNull);
      expect(anyUrl('just words'), isNotNull);

      expect(httpsOnly('http://example.com'), isNotNull);
      expect(httpsOnly('https://example.com'), isNull);
    });

    test('minLength, maxLength, length, pattern, match, and all compose', () {
      final target = TextEditingController(text: 'secret-token');
      addTearDown(target.dispose);

      expect(MREValidators.minLength(5)('abcd'), 'Enter at least 5 characters');
      expect(MREValidators.minLength(5)('abcde'), isNull);

      expect(MREValidators.maxLength(4)('abcde'), 'Enter at most 4 characters');
      expect(MREValidators.maxLength(4)('abcd'), isNull);

      expect(
        MREValidators.length(min: 6, max: 6)('12345'),
        'Enter at least 6 characters',
      );
      expect(MREValidators.length(min: 6, max: 6)('123456'), isNull);

      final slug = MREValidators.pattern(
        RegExp(r'^[a-z0-9-]+$'),
        message: 'Lowercase letters, digits, and hyphens only',
      );
      expect(slug('Bad Slug'), 'Lowercase letters, digits, and hyphens only');
      expect(slug('good-slug-1'), isNull);

      expect(MREValidators.match(() => target.text)('other'), isNotNull);
      expect(MREValidators.match(() => target.text)('secret-token'), isNull);

      final composed = MREValidators.all([
        MREValidators.required(),
        MREValidators.email(required: true),
      ]);
      expect(composed(''), const MREValidationStrings().requiredField);
      expect(composed('bad'), const MREValidationStrings().emailInvalid);
      expect(composed('ok@mrecode.net'), isNull);
    });

    test('MREValidationStrings copyWith and equality hold', () {
      const base = MREValidationStrings();
      final ar = base.copyWith(requiredField: 'مطلوب');
      expect(ar == base, isFalse);
      expect(ar.copyWith(requiredField: base.requiredField), base);
      expect(MREValidators.required(strings: ar)(''), 'مطلوب');
    });
  });

  group('MREAutofillKind, MREAutofillScope & domain autofill defaults', () {
    testWidgets('MREAutofillKind configures email LTR, hints, and keyboard', (
      tester,
    ) async {
      await _pump(
        tester,
        const MREAutofillScope(
          child: MRETextField(
            labelText: 'Email',
            autofillKind: MREAutofillKind.email,
            initialValue: 'user@example.com',
          ),
        ),
        direction: TextDirection.rtl,
      );

      expect(find.byType(AutofillGroup), findsOneWidget);
      final tf = tester.widget<TextField>(find.byType(TextField));
      expect(tf.autofillHints, const [AutofillHints.email]);
      expect(tf.keyboardType, TextInputType.emailAddress);
      expect(tf.textDirection, TextDirection.ltr);
      expect(tf.autocorrect, isFalse);
    });

    testWidgets('MREAutofillKind.name enables word capitalization', (
      tester,
    ) async {
      await _pump(
        tester,
        MRETextFormField(labelText: 'Name', autofillKind: MREAutofillKind.name),
      );

      final tf = tester.widget<TextField>(find.byType(TextField));
      expect(tf.autofillHints, const [AutofillHints.name]);
      expect(tf.textCapitalization, TextCapitalization.words);
      expect(tf.autocorrect, isTrue);
    });

    testWidgets(
      'MREPhoneField and MREAmountField expose default autofillHints',
      (tester) async {
        await _pump(
          tester,
          const Column(
            children: [
              MREPhoneField(labelText: 'Phone'),
              MREAmountField(labelText: 'Total'),
            ],
          ),
        );

        final fields = tester
            .widgetList<TextField>(find.byType(TextField))
            .toList();
        expect(fields[0].autofillHints, const [
          AutofillHints.telephoneNumberNational,
          AutofillHints.telephoneNumber,
        ]);
        expect(fields[1].autofillHints, const [
          AutofillHints.transactionAmount,
        ]);
      },
    );
  });
}

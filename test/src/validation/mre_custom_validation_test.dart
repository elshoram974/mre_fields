import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  MREFieldsTheme? fieldsTheme,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: fieldsTheme == null ? null : ThemeData(extensions: [fieldsTheme]),
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  group('Custom errorBuilder, showErrorText, showErrorBorder & callbacks', () {
    testWidgets('field-level errorBuilder replaces default caption', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      await _pump(
        tester,
        Form(
          key: formKey,
          child: MRETextFormField(
            labelText: 'Email',
            validator: MREValidators.email(),
            errorBuilder: (context, error) => Container(
              key: const Key('custom-err'),
              child: Text('! $error'),
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();

      expect(find.byKey(const Key('custom-err')), findsOneWidget);
      expect(
        find.text('! ${const MREValidationStrings().requiredField}'),
        findsOneWidget,
      );
      expect(
        find.text(const MREValidationStrings().requiredField),
        findsNothing,
      );

      await tester.enterText(find.byType(TextField), 'not-an-email');
      await tester.pump();
      expect(
        find.text('! ${const MREValidationStrings().emailInvalid}'),
        findsOneWidget,
      );
    });

    testWidgets(
      'MREFieldsTheme.errorBuilder applies across Phone, Amount, OTP & Password',
      (tester) async {
        final formKey = GlobalKey<FormState>();
        await _pump(
          tester,
          Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  MREPhoneFormField(labelText: 'Phone'),
                  MREAmountFormField(labelText: 'Amount'),
                  MREOtpFormField(labelText: 'OTP', length: 4),
                  MREPasswordFormField(labelText: 'Password', minLength: 8),
                ],
              ),
            ),
          ),
          fieldsTheme: MREFieldsTheme(
            errorBuilder: (context, error) =>
                Text('THEME::$error', key: ValueKey('theme-$error')),
          ),
        );

        expect(formKey.currentState!.validate(), isFalse);
        await tester.pump();

        expect(
          find.text('THEME::${const MREFieldsStrings().phoneEmpty}'),
          findsOneWidget,
        );
        expect(
          find.text('THEME::${const MREFieldsStrings().amountEmpty}'),
          findsOneWidget,
        );
        expect(
          find.text('THEME::${const MREFieldsStrings().otpEmpty}'),
          findsOneWidget,
        );
        expect(
          find.text('THEME::${const MREFieldsStrings().passwordEmpty}'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'callback-only validation hides text/border while reporting errors',
      (tester) async {
        final formKey = GlobalKey<FormState>();
        final events = <String?>[];

        await _pump(
          tester,
          Form(
            key: formKey,
            child: MRETextFormField(
              labelText: 'Email',
              validator: MREValidators.email(),
              showErrorText: false,
              showErrorBorder: false,
              onValidationChanged: events.add,
            ),
          ),
        );

        await tester.enterText(find.byType(TextField), 'bad-email');
        await tester.pump();
        await tester.pump();

        expect(events.last, const MREValidationStrings().emailInvalid);
        expect(
          find.text(const MREValidationStrings().emailInvalid),
          findsNothing,
        );

        final decoration = tester
            .widget<InputDecorator>(find.byType(InputDecorator))
            .decoration;
        expect(decoration.errorText, isNull);
        expect(decoration.error, isNull);

        await tester.enterText(find.byType(TextField), 'valid@mrecode.net');
        await tester.pump();
        await tester.pump();

        expect(events.last, isNull);
      },
    );

    testWidgets(
      'MREPasswordFormField supports custom checklistBuilder & onEvaluationChanged',
      (tester) async {
        MREPasswordEvaluation? lastEval;
        await _pump(
          tester,
          MREPasswordFormField(
            labelText: 'Create password',
            isNewPassword: true,
            rules: MREPasswordRules.strong,
            onEvaluationChanged: (eval) => lastEval = eval,
            checklistBuilder: (context, eval) => LinearProgressIndicator(
              key: const Key('strength-bar'),
              value: eval.progress,
            ),
          ),
        );

        expect(find.byKey(const Key('strength-bar')), findsOneWidget);
        expect(
          tester
              .widget<LinearProgressIndicator>(
                find.byKey(const Key('strength-bar')),
              )
              .value,
          0,
        );

        await tester.enterText(find.byType(TextField), 'Str0ng#Key99');
        await tester.pump();
        await tester.pump();

        expect(lastEval, isNotNull);
        expect(lastEval!.isValid, isTrue);
        expect(lastEval!.progress, 1.0);
        expect(
          tester
              .widget<LinearProgressIndicator>(
                find.byKey(const Key('strength-bar')),
              )
              .value,
          1.0,
        );
      },
    );
  });

  group('Headless validation outside fields', () {
    test('MREValidators.isEmail, isUrl, check, and checkAll work directly', () {
      expect(MREValidators.isEmail('dev@mrecode.net'), isTrue);
      expect(MREValidators.isEmail('invalid'), isFalse);

      expect(MREValidators.isUrl('https://mrecode.net'), isTrue);
      expect(
        MREValidators.isUrl('http://mrecode.net', requireHttps: true),
        isFalse,
      );

      final rules = [MREValidators.minLength(8), MREValidators.email()];
      expect(MREValidators.check('bad', rules), 'Enter at least 8 characters');
      expect(MREValidators.checkAll('bad', rules), [
        'Enter at least 8 characters',
        const MREValidationStrings().emailInvalid,
      ]);
      expect(MREValidators.checkAll('hello@mrecode.net', rules), isEmpty);
    });

    test('Domain check/evaluate helpers run without any widget', () {
      expect(MREPhoneValidators.check('+201012345678'), isNull);
      expect(MREPhoneValidators.check('123'), isNotNull);

      expect(MREAmountValidators.check('1,250.50', min: 100), isNull);
      expect(MREAmountValidators.check('5', min: 100), isNotNull);

      expect(MREOtpValidators.validate('١٢٣٤٥٦', length: 6), isNull);
      expect(MREOtpValidators.validate('123', length: 6), isNotNull);

      expect(
        MREPasswordValidators.check(
          'Str0ng#Key99',
          rules: MREPasswordRules.strong,
          confirmWith: 'Str0ng#Key99',
        ),
        isNull,
      );
      expect(
        MREPasswordValidators.check(
          'Str0ng#Key99',
          rules: MREPasswordRules.strong,
          confirmWith: 'Other',
        ),
        const MREValidationStrings().passwordMismatch,
      );

      final eval = MREPasswordValidators.evaluate(
        'Abcdef1!',
        rules: MREPasswordRules.strong,
      );
      expect(eval.isValid, isTrue);
      expect(eval.progress, 1.0);
      expect(eval.firstErrorMessage, isNull);
    });
  });
}

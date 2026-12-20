import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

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
  group('MREPasswordRules', () {
    test(
      'strong preset rejects weak inputs and passes compliant passwords',
      () {
        const rules = MREPasswordRules.strong;

        expect(rules.check(''), contains(MREPasswordError.empty));
        expect(rules.check('Ab1!'), containsAll([MREPasswordError.tooShort]));
        expect(
          rules.check('abcdefgh1!'),
          contains(MREPasswordError.missingUppercase),
        );
        expect(
          rules.check('ABCDEFGH1!'),
          contains(MREPasswordError.missingLowercase),
        );
        expect(
          rules.check('Abcdefgh!'),
          contains(MREPasswordError.missingDigit),
        );
        expect(
          rules.check('Abcdefgh1'),
          contains(MREPasswordError.missingSymbol),
        );
        expect(
          rules.check('Abcdefg1 !'),
          contains(MREPasswordError.containsSpaces),
        );
        expect(rules.check('P@ssw0rd'), contains(MREPasswordError.tooCommon));
        expect(
          rules.check('MohShora99!', identity: const ['mohshora@example.com']),
          contains(MREPasswordError.containsIdentity),
        );
        expect(
          rules.check(
            'Str0ng#Vault9',
            identity: const ['mohshora@example.com'],
          ),
          isEmpty,
        );
      },
    );

    test('enforces maxLength when configured', () {
      const rules = MREPasswordRules(minLength: 4, maxLength: 8);
      expect(rules.check('123456789'), [MREPasswordError.tooLong]);
      expect(rules.check('12345678'), isEmpty);
    });

    test('activeRules lists enabled checklist items', () {
      expect(MREPasswordRules.strong.activeRules, const [
        MREPasswordError.tooShort,
        MREPasswordError.missingUppercase,
        MREPasswordError.missingLowercase,
        MREPasswordError.missingDigit,
        MREPasswordError.missingSymbol,
        MREPasswordError.containsSpaces,
        MREPasswordError.tooCommon,
        MREPasswordError.tooLong,
      ]);
    });
  });

  group('MREPasswordField rules, checklist & confirmation', () {
    testWidgets('sets AutofillHints.newPassword when isNewPassword is true', (
      tester,
    ) async {
      await _pump(
        tester,
        const MREPasswordField(labelText: 'New password', isNewPassword: true),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.autofillHints, const [AutofillHints.newPassword]);
    });

    testWidgets('renders MREPasswordChecklist and validates confirmOf', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      final primary = TextEditingController();
      addTearDown(primary.dispose);

      await _pump(
        tester,
        Form(
          key: formKey,
          child: Column(
            children: [
              MREPasswordFormField(
                required: true,
                controller: primary,
                labelText: 'Create password',
                isNewPassword: true,
                rules: MREPasswordRules.strong,
                identity: const ['shora@mrecode.net'],
                showChecklist: true,
              ),
              MREPasswordFormField(
                labelText: 'Confirm password',
                isNewPassword: true,
                confirmOf: () => primary.text,
              ),
            ],
          ),
        ),
      );

      expect(find.byType(MREPasswordChecklist), findsOneWidget);
      expect(formKey.currentState!.validate(), isFalse);

      final fields = find.byType(TextField);
      await tester.enterText(fields.first, 'Str0ng#Key99');
      await tester.enterText(fields.last, 'Different99!');
      await tester.pump();

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(
        find.text(const MREValidationStrings().passwordMismatch),
        findsOneWidget,
      );

      await tester.enterText(fields.last, 'Str0ng#Key99');
      await tester.pump();
      expect(formKey.currentState!.validate(), isTrue);
    });
  });
}

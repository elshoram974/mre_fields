import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

List<String> _texts(MREFieldsStrings s) => [
  s.clearTooltip,
  s.countryPickerTitle,
  s.countrySearchHint,
  s.noCountriesFound,
  s.removeImageTooltip,
  s.replaceImageTooltip,
  s.closeViewerTooltip,
  s.pasteImageLabel,
  s.attachedImageLabel,
  s.phoneTooShort,
  s.phoneTooLong,
  s.phoneInvalid,
  s.phoneUnknownCountry,
  s.phoneCountryNotAllowed,
  s.phoneMissingCountry,
  s.phoneTypeNotAllowed,
  s.amountInvalid,
  s.amountNegativeNotAllowed,
  s.amountZeroNotAllowed,
  s.amountBelowMinimum,
  s.amountAboveMaximum,
  s.amountTooManyDecimals,
  s.otpIncomplete,
  s.otpInvalid,
  s.showPasswordTooltip,
  s.hidePasswordTooltip,
  s.capsLockActive,
  s.passwordTooShort,
  s.validation.requiredField,
  s.validation.emailInvalid,
  s.validation.urlInvalid,
  s.validation.tooShort,
  s.validation.tooLong,
  s.validation.mismatch,
  s.validation.passwordTooLong,
  s.validation.passwordNeedsUppercase,
  s.validation.passwordNeedsLowercase,
  s.validation.passwordNeedsDigit,
  s.validation.passwordNeedsSymbol,
  s.validation.passwordNoSpaces,
  s.validation.passwordTooCommon,
  s.validation.passwordContainsIdentity,
  s.validation.passwordMismatch,
];

class _AnyLocale extends LocalizationsDelegate<MaterialLocalizations> {
  const _AnyLocale();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultMaterialLocalizations());

  @override
  bool shouldReload(_AnyLocale old) => false;
}

Widget _app(Locale? locale, Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme,
  home: locale == null
      ? Scaffold(body: child)
      : Localizations(
          locale: locale,
          delegates: const [DefaultWidgetsLocalizations.delegate, _AnyLocale()],
          child: Scaffold(body: child),
        ),
);

Future<MREFieldsStrings> _read(
  WidgetTester tester,
  Locale? locale, {
  ThemeData? theme,
}) async {
  late MREFieldsStrings strings;
  await tester.pumpWidget(
    _app(
      locale,
      Builder(
        builder: (context) {
          strings = MREFieldsTheme.of(context).strings;
          return const SizedBox.shrink();
        },
      ),
      theme: theme,
    ),
  );
  return strings;
}

void main() {
  _textRequiredTests();
  group('MREFieldsTranslations', () {
    test('every built-in language has every text, translated', () {
      final english = _texts(MREFieldsTranslations.english);
      for (final code in MREFieldsTranslations.supportedLanguageCodes) {
        final texts = _texts(MREFieldsTranslations.forLocale(Locale(code)));
        expect(texts.length, english.length);
        expect(texts.every((t) => t.trim().isNotEmpty), isTrue, reason: code);
        if (code == 'en') continue;
        for (var i = 0; i < texts.length; i++) {
          expect(texts[i], isNot(english[i]), reason: '$code text #$i');
        }
      }
    });

    test('keeps the placeholders of the messages that have one', () {
      final ar = MREFieldsTranslations.arabic.validation;
      expect(ar.tooShort, contains('{min}'));
      expect(ar.tooLong, contains('{max}'));
      expect(ar.passwordTooLong, contains('{max}'));
    });

    test('an unsupported or missing locale gives English', () {
      expect(
        MREFieldsTranslations.forLocale(null),
        MREFieldsTranslations.english,
      );
      expect(
        MREFieldsTranslations.forLocale(const Locale('xx')),
        MREFieldsTranslations.english,
      );
    });
  });

  group('the texts of a field follow the locale', () {
    testWidgets('Arabic locale gives the Arabic texts', (tester) async {
      final strings = await _read(tester, const Locale('ar'));
      expect(strings, MREFieldsTranslations.arabic);
    });

    testWidgets('no localization widget gives English', (tester) async {
      final strings = await _read(tester, null);
      expect(strings, MREFieldsTranslations.english);
    });

    testWidgets('texts set on the theme win over the locale', (tester) async {
      const mine = MREFieldsStrings(clearTooltip: 'Mine');
      final strings = await _read(
        tester,
        const Locale('ar'),
        theme: ThemeData(extensions: const [MREFieldsTheme(strings: mine)]),
      );
      expect(strings.clearTooltip, 'Mine');
    });

    testWidgets('a form field shows its error in the locale', (tester) async {
      final key = GlobalKey<FormState>();
      await tester.pumpWidget(
        _app(
          const Locale('ar'),
          Form(key: key, child: MREAmountFormField(required: true)),
        ),
      );
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(
        find.text(MREFieldsTranslations.arabic.validation.requiredField),
        findsOneWidget,
      );
    });
  });

  group('required', () {
    testWidgets('is false by default on every form field', (tester) async {
      final key = GlobalKey<FormState>();
      await tester.pumpWidget(
        _app(
          null,
          Form(
            key: key,
            child: Column(
              children: [
                MREAmountFormField(),
                MREPasswordFormField(),
                MREOtpFormField(length: 4),
                MREPhoneFormField(),
              ],
            ),
          ),
        ),
      );
      expect(key.currentState!.validate(), isTrue);
    });
  });
}

void _textRequiredTests() {
  group('MRETextFormField required', () {
    testWidgets('is false by default and accepts empty text', (tester) async {
      final key = GlobalKey<FormState>();
      await tester.pumpWidget(
        _app(null, Form(key: key, child: MRETextFormField())),
      );
      expect(key.currentState!.validate(), isTrue);
    });

    testWidgets('refuses empty text with the message of the locale', (
      tester,
    ) async {
      final key = GlobalKey<FormState>();
      await tester.pumpWidget(
        _app(
          const Locale('ar'),
          Form(key: key, child: MRETextFormField(required: true)),
        ),
      );
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(
        find.text(MREFieldsTranslations.arabic.validation.requiredField),
        findsOneWidget,
      );
    });

    testWidgets('uses requiredMessage, then runs the validator', (
      tester,
    ) async {
      final key = GlobalKey<FormState>();
      final controller = TextEditingController();
      await tester.pumpWidget(
        _app(
          null,
          Form(
            key: key,
            child: MRETextFormField(
              controller: controller,
              required: true,
              requiredMessage: 'Fill me',
              validator: (v) => v == 'bad' ? 'Not allowed' : null,
            ),
          ),
        ),
      );
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Fill me'), findsOneWidget);

      controller.text = 'bad';
      await tester.pump();
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Not allowed'), findsOneWidget);

      controller.text = 'good';
      await tester.pump();
      expect(key.currentState!.validate(), isTrue);
    });
  });
}

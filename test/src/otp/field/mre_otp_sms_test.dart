import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

class _FakeSmsReader implements MRESmsOtpReader {
  final List<Completer<String?>> sessions = [];
  int cancels = 0;
  int? lastLength;
  MREOtpMode? lastMode;
  String? lastSender;

  @override
  Future<String?> listenForCode({
    required int length,
    MREOtpMode mode = MREOtpMode.digitsOnly,
    String? senderPhoneNumber,
  }) {
    lastLength = length;
    lastMode = mode;
    lastSender = senderPhoneNumber;
    final completer = Completer<String?>();
    sessions.add(completer);
    return completer.future;
  }

  @override
  Future<void> cancel() async => cancels++;
}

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
  group('mreExtractOtpFromSms', () {
    test('finds the code of the requested length in a full message', () {
      expect(
        mreExtractOtpFromSms(
          'Your code is 482910. Valid for 5 minutes.',
          length: 6,
        ),
        '482910',
      );
      expect(
        mreExtractOtpFromSms('Order 12345678 code 4821', length: 4),
        '4821',
      );
    });

    test(
      'reads Arabic-Indic, Persian and full-width digits in the message',
      () {
        expect(
          mreExtractOtpFromSms('كود التحقق هو ١٢٣٤٥٦', length: 6),
          '123456',
        );
        expect(mreExtractOtpFromSms('کد شما ۹۸۷۶۵۴ است', length: 6), '987654');
        expect(mreExtractOtpFromSms('Code ０１２３４５', length: 6), '012345');
      },
    );

    test('ignores digit runs longer or shorter than the code length', () {
      expect(mreExtractOtpFromSms('Ref 1234567 amount 12', length: 6), isNull);
      expect(mreExtractOtpFromSms('', length: 6), isNull);
    });

    test('alphanumeric mode prefers a token with a digit over plain words', () {
      expect(
        mreExtractOtpFromSms(
          'Your code from us is A7K9Q2',
          length: 6,
          mode: MREOtpMode.alphanumeric,
        ),
        'A7K9Q2',
      );
    });
  });

  group('MREOtpValidators', () {
    test('reports empty, incomplete and invalid characters', () {
      expect(MREOtpValidators.check(''), MREOtpError.empty);
      expect(MREOtpValidators.check('123'), MREOtpError.incomplete);
      expect(MREOtpValidators.check('12a456'), MREOtpError.invalidCharacters);
      expect(MREOtpValidators.check('123456'), isNull);
      expect(MREOtpValidators.check('١٢٣ - ٤٥٦'), isNull);
      expect(
        MREOtpValidators.check('ab12cd', mode: MREOtpMode.alphanumeric),
        isNull,
      );
    });

    test('valid() uses localizable messages and honors required', () {
      final validator = MREOtpValidators.valid(length: 4, required: true);
      expect(validator(''), const MREFieldsStrings().validation.requiredField);
      expect(validator('12'), const MREFieldsStrings().otpIncomplete);
      expect(validator('12x4'), const MREFieldsStrings().otpInvalid);
      expect(validator('1234'), isNull);
      expect(MREOtpValidators.valid(length: 4)(''), isNull);
    });
  });

  group('SMS autofill in MREOtpField', () {
    testWidgets('fills the field and completes when the user allows the SMS', (
      tester,
    ) async {
      final reader = _FakeSmsReader();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final completed = <String>[];

      await _pump(
        tester,
        MREOtpField(
          controller: controller,
          smsReader: reader,
          smsSenderPhoneNumber: 'MyBank',
          onCompleted: completed.add,
        ),
      );

      expect(reader.sessions, hasLength(1));
      expect(reader.lastLength, 6);
      expect(reader.lastMode, MREOtpMode.digitsOnly);
      expect(reader.lastSender, 'MyBank');

      reader.sessions.single.complete('٤٨٢٩١٠');
      await tester.pump();

      expect(controller.text, '482910');
      expect(completed, ['482910']);
    });

    testWidgets('a denied or timed-out request leaves the field untouched', (
      tester,
    ) async {
      final reader = _FakeSmsReader();
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await _pump(
        tester,
        MREOtpField(controller: controller, smsReader: reader),
      );
      reader.sessions.single.complete(null);
      await tester.pump();

      expect(controller.text, isEmpty);
    });

    testWidgets('cancels the listener and ignores a late code after dispose', (
      tester,
    ) async {
      final reader = _FakeSmsReader();
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await _pump(
        tester,
        MREOtpField(controller: controller, smsReader: reader),
      );
      await _pump(tester, const SizedBox.shrink());
      expect(reader.cancels, greaterThan(0));

      reader.sessions.single.complete('123456');
      await tester.pump();
      expect(controller.text, isEmpty);
    });

    testWidgets('does not listen when disabled, read-only or switched off', (
      tester,
    ) async {
      for (final field in [
        (MRESmsOtpReader reader) =>
            MREOtpField(smsReader: reader, enabled: false),
        (MRESmsOtpReader reader) =>
            MREOtpField(smsReader: reader, readOnly: true),
        (MRESmsOtpReader reader) =>
            MREOtpField(smsReader: reader, enableSmsAutofill: false),
      ]) {
        final reader = _FakeSmsReader();
        await _pump(tester, field(reader));
        expect(reader.sessions, isEmpty);
      }
    });

    testWidgets('stops listening once the code is complete by typing', (
      tester,
    ) async {
      final reader = _FakeSmsReader();
      await _pump(tester, MREOtpField(smsReader: reader, length: 4));
      expect(reader.sessions, hasLength(1));

      await tester.enterText(find.byType(TextField), '1234');
      await tester.pump();

      expect(reader.cancels, greaterThan(0));
    });

    testWidgets('the backing input carries the oneTimeCode autofill hint', (
      tester,
    ) async {
      await _pump(
        tester,
        MREOtpField(smsReader: _FakeSmsReader(), enableSmsAutofill: false),
      );
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autofillHints, contains('oneTimeCode'));
      expect(find.byType(AutofillGroup), findsOneWidget);
    });
  });

  test('the platform reader is a no-op off Android and off the web', () async {
    const reader = MREPlatformSmsOtpReader();
    expect(await reader.listenForCode(length: 6), isNull);
    await reader.cancel();
  });
}

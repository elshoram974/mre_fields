# OTP verification field

`MREOtpField` and `MREOtpFormField` render segmented verification cells backed
by a single input so OS SMS autofill (`AutofillHints.oneTimeCode`), full-code
paste, Arabic-Indic and Persian digits, and keyboard navigation work reliably.
Cells always lay out left-to-right even inside RTL interfaces, and shrink
automatically on narrow screens so they never overflow.

![Typing and pasting a six-digit verification code](https://raw.githubusercontent.com/elshoram974/mre_fields/main/doc/images/otp-field.gif)

<!-- snippet: basic -->
```dart
final field = MREOtpField(
  labelText: 'Verification code',
  length: 6,
  onCompleted: (code) => verifyCode(code),
);
```

## Validate inside a form

`MREOtpFormField` checks empty and incomplete codes using `MREFieldsStrings`
(`otpEmpty` and `otpIncomplete`), saves the normalized code, and restores the
initial code on `FormState.reset`:

<!-- snippet: form -->
```dart
final form = Form(
  key: formKey,
  child: MREOtpFormField(
    labelText: 'Enter 6-digit code',
    length: 6,
    onCompleted: verifyCode,
  ),
);
```

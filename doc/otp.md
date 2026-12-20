# OTP verification field

`MREOtpField` and `MREOtpFormField` render segmented verification cells backed
by a single input so SMS autofill, full-code paste, Arabic-Indic and Persian
digits, and keyboard navigation work reliably. Cells always lay out
left-to-right even inside RTL interfaces, and shrink automatically on narrow
screens so they never overflow.

![Typing and pasting a six-digit verification code](https://raw.githubusercontent.com/elshoram974/mre_fields/main/doc/images/otp-field.gif)

<!-- snippet: basic -->
```dart
final field = MREOtpField(
  labelText: 'Verification code',
  length: 6,
  onCompleted: (code) => verifyCode(code),
);
```

## SMS autofill across platforms (Android "Allow" sheet, iOS & Web)

When `enableSmsAutofill` is `true` (the default), `MREOtpField` combines three
zero-permission OS mechanisms automatically:

- **Android (SMS User Consent API)**: Google Play Services listens for the next
  incoming SMS containing a one-time code and presents Android's native system
  bottom sheet (*"Allow `<App>` to read the message below and enter the code?"*).
  No `READ_SMS` manifest permission or app-hash suffix is required. When the user
  taps **Allow**, `mreExtractOtpFromSms` extracts the code (including Arabic-Indic
  `٠-٩` and Persian `۰-۹` digits), fills every cell, and triggers `onCompleted`.
- **iOS & Android keyboards**: The hidden backing input stays inside an
  `AutofillGroup` with `AutofillHints.oneTimeCode` so keyboard code suggestions
  fill all cells in one tap.
- **Web (WebOTP API)**: Calls `navigator.credentials.get({ otp: { transport: ['sms'] } })`
  on browsers that support WebOTP (`@<domain> #<code` SMS format) and aborts
  cleanly on dispose.

Optionally restrict Android's consent prompt to a known sender number or inject
a custom `MRESmsOtpReader` in widget tests:

<!-- snippet: sms -->
```dart
final field = MREOtpField(
  labelText: 'SMS code',
  length: 6,
  enableSmsAutofill: true,
  smsSenderPhoneNumber: '+15550199',
  onCompleted: verifyCode,
);
```

## Validate inside a form

`MREOtpFormField` checks empty, incomplete, and invalid codes using
`MREOtpValidators` and `MREFieldsStrings` (`validation.requiredField`, `otpIncomplete`,
`otpInvalid`), saves the normalized code, and restores the initial code on
`FormState.reset`:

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

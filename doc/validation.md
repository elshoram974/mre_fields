# Validation & autofill

`MREValidators` provides localizable `FormFieldValidator<String>` rules for text
inputs, while `MREAutofillKind` and `MREAutofillScope` wire OS password managers
and address autofill with zero boilerplate.

## Compose validators

Combine any number of rules in order with `MREValidators.all` — the first
non-null error message stops evaluation:

<!-- snippet: compose -->
```dart
final emailField = MRETextFormField(
  labelText: 'Work email',
  autofillKind: MREAutofillKind.email,
  validator: MREValidators.all([
    MREValidators.required(),
    MREValidators.email(),
  ]),
);
```

Available rules on `MREValidators`:

| Rule | Checks |
|---|---|
| `MREValidators.required()` | Non-empty (trims whitespace by default) |
| `MREValidators.email()` | Standard `local@domain.tld` email syntax |
| `MREValidators.url()` | `http` / `https` URL with host (`requireHttps` optional) |
| `MREValidators.minLength(min)` | Minimum character count |
| `MREValidators.maxLength(max)` | Maximum character count |
| `MREValidators.length(min:, max:)` | Optional lower and upper character bounds |
| `MREValidators.pattern(regExp, message:)` | Matches custom `Pattern` |
| `MREValidators.match(() => controller.text)` | Matches a `ValueGetter<String>` |
| `MREValidators.all([...])` | Runs validators in sequence |

Domain fields also ship dedicated validators: `MREPhoneValidators`,
`MREAmountValidators`, `MREOtpValidators`, and `MREPasswordValidators`.

## Autofill presets and scopes

Pass `autofillKind` on `MRETextField` or `MRETextFormField` to set platform
`autofillHints`, keyboard type, capitalization, autocorrect, and LTR direction
lock together. Wrap related fields in `MREAutofillScope` and call
`mreFinishAutofill()` after validation succeeds so iOS Keychain, Google Password
Manager, and browsers offer to save them:

<!-- snippet: autofill -->
```dart
final form = MREAutofillScope(
  child: Form(
    key: formKey,
    child: Column(
      children: [
        MRETextFormField(
          labelText: 'Full name',
          autofillKind: MREAutofillKind.name,
          validator: MREValidators.required(),
        ),
        MRETextFormField(
          labelText: 'Email',
          autofillKind: MREAutofillKind.email,
          validator: MREValidators.email(),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              mreFinishAutofill();
            }
          },
          child: const Text('Continue'),
        ),
      ],
    ),
  ),
);
```

Specialized fields configure OS autofill out of the box:

- `MREPhoneField` / `MREPhoneFormField`: `telephoneNumber` + `telephoneNumberNational`
- `MREAmountField` / `MREAmountFormField`: `transactionAmount`
- `MREOtpField` / `MREOtpFormField`: `oneTimeCode` + Android SMS User Consent `"Allow"` sheet + WebOTP
- `MREPasswordField` / `MREPasswordFormField`: `password` (or `newPassword` when `isNewPassword: true`)

## Translate validation messages

Override defaults once on `MREFieldsTheme` via `MREValidationStrings` (or pass
`strings` / `errorText` per validator):

<!-- snippet: translate -->
```dart
const theme = MREFieldsTheme(
  strings: MREFieldsStrings(
    validation: MREValidationStrings(
      requiredField: 'هذا الحقل مطلوب',
      emailInvalid: 'أدخل بريداً إلكترونياً صحيحاً',
      passwordMismatch: 'كلمتا المرور غير متطابقتين',
    ),
  ),
);
```

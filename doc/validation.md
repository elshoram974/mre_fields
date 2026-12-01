# Validation & autofill

`MREValidators` provides localizable `FormFieldValidator<String>` rules and
direct headless checks, every field lets you customize or hide error rendering
(`errorBuilder`, `showErrorText`, `showErrorBorder`, `onValidationChanged`), and
`MREAutofillKind` / `MREAutofillScope` wire OS password managers and address
autofill.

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
| `MREValidators.email()` / `isEmail(text)` | Standard `local@domain.tld` email syntax |
| `MREValidators.url()` / `isUrl(text)` | `http` / `https` URL with host (`requireHttps` optional) |
| `MREValidators.minLength(min)` | Minimum character count |
| `MREValidators.maxLength(max)` | Maximum character count |
| `MREValidators.length(min:, max:)` | Optional lower and upper character bounds |
| `MREValidators.pattern(regExp, message:)` | Matches custom `Pattern` |
| `MREValidators.match(() => controller.text)` | Matches a `ValueGetter<String>` |
| `MREValidators.all([...])` | Runs validators in sequence |
| `MREValidators.check(value, [...])` | Headless check returning first error or `null` |
| `MREValidators.checkAll(value, [...])` | Headless check returning every failing error |

## Custom error UI & validation callbacks

Every field (`MRETextField`, `MREPhoneField`, `MREAmountField`, `MREOtpField`,
`MREPasswordField`) and form field (`*FormField`) gives you full control over
how validation errors appear:

- **`errorBuilder`** (on a single field, or globally on `MREFieldsTheme.errorBuilder`):
  replaces Material's caption with your own widget while keeping the error border.
- **`onValidationChanged`** (on all `*FormField`s): fires whenever the active
  validation error changes (`String?` — `null` when valid).
- **`showErrorText: false`** / **`showErrorBorder: false`**: suppresses the
  built-in caption (and optionally the red border) so you can display errors in
  a BLoC/Cubit state, toast, or summary banner instead.

<!-- snippet: custom_error -->
```dart
// 1. Custom error widget (per field, or globally on MREFieldsTheme.errorBuilder):
final styledField = MRETextFormField(
  labelText: 'Email',
  autofillKind: MREAutofillKind.email,
  validator: MREValidators.email(),
  errorBuilder: (context, message) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        Icon(
          Icons.error_outline_rounded,
          size: 16,
          color: Theme.of(context).colorScheme.error,
        ),
        const SizedBox(width: 6),
        Flexible(child: Text(message)),
      ],
    ),
  ),
);

// 2. Callback-only mode (hide built-in text and send errors to BLoC / Cubit / banner):
final callbackField = MREPhoneFormField(
  labelText: 'Phone',
  showErrorText: false,
  onValidationChanged: onEmailError,
);
```

## Validate outside fields (BLoC, Cubit, plain `TextFormField`)

Every validator can be called directly in pure Dart code without mounting any
`mre_fields` widget, or passed to Flutter's own `TextFormField(validator: ...)`:

<!-- snippet: headless -->
```dart
final emailOk = MREValidators.isEmail(email);
final allEmailErrors = MREValidators.checkAll(email, [
  MREValidators.required(),
  MREValidators.email(),
]);
final phoneError = MREPhoneValidators.check(phone);
final amountError = MREAmountValidators.check(amount, min: 10, max: 5000);
```

Domain validators with headless helpers:

- `MREPhoneValidators.check(input)` & `MREPhoneNumber.parse(input)`
- `MREAmountValidators.check(input)` & `MREAmountValue.parse(input)`
- `MREOtpValidators.check(input)` (`MREOtpError?`) & `MREOtpValidators.validate(input)` (`String?`)
- `MREPasswordValidators.evaluate(input)` (`MREPasswordEvaluation`) & `MREPasswordValidators.check(input)` (`String?`)

## Autofill presets and scopes

Pass `autofillKind` on `MRETextField` or `MRETextFormField` to set platform
`autofillHints`, keyboard type, capitalization, autocorrect, and LTR direction
lock together. Wrap related fields in `MREAutofillScope` and call
`mreFinishAutofill()` after validation succeeds:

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

## Translate validation messages

Override defaults once on `MREFieldsTheme` via `MREValidationStrings`:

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

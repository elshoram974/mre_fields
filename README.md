# mre_fields

[![pub package](https://img.shields.io/pub/v/mre_fields.svg)](https://pub.dev/packages/mre_fields)
[![pub points](https://img.shields.io/pub/points/mre_fields)](https://pub.dev/packages/mre_fields/score)
[![CI](https://github.com/elshoram974/mre_fields/actions/workflows/ci.yml/badge.svg)](https://github.com/elshoram974/mre_fields/actions/workflows/ci.yml)
[![Flutter 3.47.0+](https://img.shields.io/badge/Flutter-%E2%89%A5%203.47.0-02569B?logo=flutter&logoColor=white)](#platform-support)
[![License: BSD-3-Clause](https://img.shields.io/badge/license-BSD--3--Clause-blue.svg)](LICENSE)

Ordinary and form fields for Flutter with **Unicode-wide text direction**, **phone numbers from any country**, and **pasted
images**. Everything uses your own `ThemeData` and can be translated.

![A text field and a plain text follow the language being typed: left to right for English, right to left for Arabic](https://raw.githubusercontent.com/elshoram974/mre_fields/main/doc/images/text-direction.gif)

## What you get

- **Direction for every Unicode writing system.** Pinned Unicode 17.0.0 data
  covers LTR and RTL scripts, including supplementary planes. Arabic and English
  are examples, not limits. Plain text and existing widgets use the same helpers.
- **A phone field that checks every country.** 245 countries and regions, a
  searchable country picker, and a clear message for each problem. Paste
  `+20 101 234 5678` and the country switches to Egypt on its own.
- **Choose which countries are accepted.** Allow only some, drop some, pin
  favorites, or hide picker entries while still accepting their numbers.
- **Optional phone localization.** Import only the country-name and phone-message
  languages you need, or supply your own names and messages.
- **Paste images into a field.** Keep them inside the input border with open, remove and
  replace, or hand them to your code.
- **Zero-permission OTP SMS autofill.** Android's native Google Play Services
  **SMS User Consent** *"Allow"* sheet (no `READ_SMS` permission needed), WebOTP
  in browsers, and `AutofillHints.oneTimeCode` keyboard autofill on iOS and Android.
- **Password creation rules & full form validation.** `MREPasswordRules.strong`,
  live `MREPasswordChecklist` (or custom `checklistBuilder`), `confirmOf`
  matching, `MREValidators`, custom `errorBuilder` (per-field or global on
  `MREFieldsTheme`), callback-only validation (`onValidationChanged` +
  `showErrorText: false`), headless validators (`check`, `checkAll`, `evaluate`),
  and `MREAutofillKind` / `MREAutofillScope`.
- **One theme, one place for texts.** Radius and padding for every field in one
  spot, every text and error message replaceable for translation.
- **Pieces you can use alone.** The rules are plain functions and classes:
  parse a phone number, detect a direction or filter suggestions with no widget.
- **Six platforms.** Android, iOS, web, macOS, Windows and Linux.

## Install

```yaml
dependencies:
  mre_fields: ^0.8.0
```

```dart
import 'package:mre_fields/mre_fields.dart';
// Or import only the slice you need:
// import 'package:mre_fields/direction.dart';
// import 'package:mre_fields/text.dart';
// import 'package:mre_fields/validation.dart';
// import 'package:mre_fields/phone.dart';
// import 'package:mre_fields/amount.dart';
// import 'package:mre_fields/otp.dart';
// import 'package:mre_fields/password.dart';
```

## Quick start

**1. Register the theme once.** Skip this to use the defaults.

<!-- snippet: theme/global -->
```dart
final app = MaterialApp(
  theme: ThemeData(
    extensions: const [
      MREFieldsTheme(
        fieldBorderRadius: 16,
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
    ],
  ),
  home: const HomePage(),
);
```

**2. A text field that follows the language.**

<!-- snippet: text_field/basic -->
```dart
final field = MRETextField(
  labelText: 'Name',
  hintText: 'Type in any language',
  showClearButton: true,
);
```

**3. A phone field.** `number.e164` is the number to save, `null` until it is valid.

<!-- snippet: phone/basic -->
```dart
final field = MREPhoneFormField(
  labelText: 'Phone number',
  onChanged: (number) {
    if (number.isValid) {
      saveNumber(number.e164!); // '+201012345678'
    }
  },
);
```

![Typing, pasting and picking a phone number: the flag and dial code follow, and the number is checked](https://raw.githubusercontent.com/elshoram974/mre_fields/main/doc/images/phone-field.gif)

**4. Monetary amounts, OTP codes and passwords.**

<!-- snippet: amount/basic -->
```dart
final field = MREAmountField(
  labelText: 'Amount',
  currencySuffix: ' EGP',
  decimalDigits: 2,
  showClearButton: true,
);
```

![Typing grouped amounts, Arabic-Indic digits and checking bounds](https://raw.githubusercontent.com/elshoram974/mre_fields/main/doc/images/amount-field.gif)

<!-- snippet: otp/basic -->
```dart
final field = MREOtpField(
  labelText: 'Verification code',
  length: 6,
  onCompleted: (code) => verifyCode(code),
);
```

![Typing and pasting a six-digit verification code](https://raw.githubusercontent.com/elshoram974/mre_fields/main/doc/images/otp-field.gif)

<!-- snippet: password/basic -->
```dart
const field = MREPasswordField(labelText: 'Password', showClearButton: true);
```

![Toggling password visibility and checking minimum length](https://raw.githubusercontent.com/elshoram974/mre_fields/main/doc/images/password-field.gif)

**5. Optional: let users paste or drop images.**

<!-- snippet: attachments/quick -->
```dart
final field = MRETextField(
  labelText: 'Message',
  maxLines: 3,
  imagePaste: MREImageAttachmentPaste(maxImages: 4, showCounter: true),
);
```

![Pasting three images into a field: they appear under it, each with remove and replace buttons](https://raw.githubusercontent.com/elshoram974/mre_fields/main/doc/images/image-paste.gif)

Run the example app to try everything:

```bash
cd example
flutter run   # any device: phone, desktop or web
```

## What you can do

| I want to... | Use | Guide |
|---|---|---|
| Show text in its own direction | `MREAutoText`, `Text.autoDirection()` | [Text direction](doc/text.md) |
| A form field that follows the language | `MRETextField` | [Text field](doc/text_field.md) |
| Ask for a phone number | `MREPhoneField`, `MREPhoneFormField` | [Phone](doc/phone.md) |
| Accept only some countries or line types | `MRECountrySelection`, `MREPhoneType` | [Phone](doc/phone.md) |
| Validate a phone number in any field | `MREPhoneValidators.valid` | [Phone](doc/phone.md) |
| Ask for a monetary or numeric amount | `MREAmountField`, `MREAmountFormField`, `MREAmountValue` | [Amount](doc/amount.md) |
| Ask for an OTP code with Android SMS "Allow" sheet & WebOTP | `MREOtpField`, `MREOtpFormField`, `MRESmsOtpReader` | [OTP](doc/otp.md) |
| Create or check a password with live rules & confirmation | `MREPasswordField`, `MREPasswordFormField`, `MREPasswordRules` | [Password](doc/password.md) |
| Validate emails, URLs, lengths & configure OS autofill | `MREValidators`, `MREAutofillKind`, `MREAutofillScope` | [Validation & autofill](doc/validation.md) |
| Paste or drop images into a field | `MRETextField(imagePaste:)` | [Image paste](doc/attachments.md) |
| Change radius, padding and texts everywhere | `MREFieldsTheme`, `MREFieldsStrings` | [Theme](doc/theme.md) |
| Find a country however it is spelled | the picker search, `mreFoldSearchText` | [Phone](doc/phone.md) |
| Use the rules with no widget | `MREPhoneNumber.parse`, `detectTextDirection`, `mreFilterSuggestions`, `mreFoldSearchText` | [Functions](doc/functions.md) |

### Choose the countries

<!-- snippet: phone/selection -->
```dart
const selection = MRECountrySelection(
  include: {'SA', 'AE', 'KW', 'QA', 'BH', 'OM'},
  favorites: ['SA', 'AE'],
  initial: 'SA',
);

final field = MREPhoneFormField(selection: selection);
```

### Read a phone number in code

<!-- snippet: phone/parse -->
```dart
final number = MREPhoneNumber.parse('+20 101 234 5678');

final country = number.country!.name; // 'Egypt'
final e164 = number.e164; // '+201012345678'
final nice = number.international; // '+20 10 12345678'
final valid = number.isValid; // true
```

### The other rules without a widget

<!-- snippet: functions/quick -->
```dart
final direction = detectTextDirection('مرحبا'); // TextDirection.rtl
final isRtl = '123 hello'.isRtl; // false
final cities = mreFilterSuggestions(allCities, 'ai'); // ['Cairo']
final type = mreSniffImageMimeType(bytes); // 'image/png' or null
```

## Change one field, or all of them

Order of priority: a widget parameter, then `MREFieldsTheme`, then your
`InputDecorationTheme`, then the default.

<!-- snippet: theme/one_field -->
```dart
final field = MRETextField(
  labelText: 'Search',
  borderRadius: 28, // this field only; the theme keeps its own radius
  contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
);
```

Dark mode, breakpoints and translated texts are in [the theme guide](doc/theme.md).

## Platform support

| Platform | Text direction, text field, phone | Images arrive through |
|---|---|---|
| Android | yes | selection menu, on-screen keyboard (stickers, GIFs, images) |
| iOS | yes | selection menu |
| Web | yes | browser paste event (Ctrl or Cmd + V), selection menu |
| macOS, Windows, Linux | yes | paste shortcut, selection menu |

Needs Flutter 3.47.0 or newer (Dart 3.13). CI runs the tests on 3.47.0, on the
latest stable and on beta, and builds the example on every platform. The package
also compiles to WebAssembly.

## Questions

**How is the direction chosen?** The first strong Unicode character decides.
Weak/neutral characters before it are skipped, so `،Hello` is left to right.
Some punctuation has a strong direction in Unicode. Without a strong character,
widgets keep ambient direction. Detection reads at most 256 UTF-16 code units;
see [the direction guide](doc/text.md) for the full contract.

**Which languages count as right to left?** Every right-to-left script:
Arabic, Hebrew, Persian, Urdu, Pashto, Kurdish (Sorani), Syriac, Thaana, N'Ko
and more.

**Where do the phone rules come from?** The libphonenumber data, through the
[phone_numbers_parser](https://pub.dev/packages/phone_numbers_parser) package.
Your code uses `MREPhoneNumber`, so it does not depend on it.

**Can I show country names in my language?** Yes. Pass `countryNameBuilder` to
the phone field and your texts through `MREFieldsStrings`. See
[the phone guide](doc/phone.md).

**What if I want a fixed direction?** Set `textDirection` on the field, for
example `TextDirection.ltr` for emails and links.

**Does it work inside a `Form`?** Use `MRETextFormField` and `MREPhoneFormField`. They take a
`validator`, an `onSaved` and a `fieldKey` like `TextFormField`.

**Does image paste need permissions?** Not on the web: the browser gives the
image in its paste event. Mobile systems may show their own notice when an app
reads the clipboard.

## Documentation

- [API reference](https://pub.dev/documentation/mre_fields/latest/)
- Guides: [theme](doc/theme.md), [text direction](doc/text.md),
  [text field](doc/text_field.md), [validation & autofill](doc/validation.md),
  [phone](doc/phone.md), [amount](doc/amount.md), [OTP](doc/otp.md),
  [password](doc/password.md), [image paste](doc/attachments.md),
  [functions](doc/functions.md)
- [Example app](example/example.md) and [changelog](CHANGELOG.md)

## Contributing

```bash
flutter pub get
flutter analyze
flutter test
flutter widget-preview start   # preview any widget with @MREPreview()
```

## License

BSD 3-Clause. See [LICENSE](LICENSE).

## Ordinary fields and forms

Use `MRETextField` and `MREPhoneField` for standalone input. Use
`MRETextFormField` and `MREPhoneFormField` for `Form.validate`, `Form.save` and
`Form.reset`. The phone form saves an `MREPhoneNumber` and resets both its country
and digits. Both phone variants accept `decoration`.

### Migrating from 0.2

Replace old `MRETextField` / `MREPhoneField` uses that need form behavior with
`MRETextFormField` / `MREPhoneFormField`. Phone form keys now use
`GlobalKey<FormFieldState<MREPhoneNumber>>`. Image attachments now appear inside
the field above its text. Custom `MREImagePasteScope` builders must place
`hooks.attachments` in their own layout. Use `MREImageCallbackPaste` to own the
entire presentation, or `MREImageAttachmentPaste(builder: ...)` to customize
in-field attachments.

The direction data is distributed under the [Unicode License](UNICODE-LICENSE.txt).

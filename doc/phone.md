`MREPhoneField` is an ordinary phone input. `MREPhoneFormField` adds built-in
localized validation, structured `onSaved` and country-plus-digits reset.
Both accept `decoration`, controller, country selection and presentation options.

## A field

The country button shows the flag and the dial code. Tap it to pick another
country. `number.e164` is the number to save or send.

<!-- snippet: basic -->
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

## What it does for the user

| The user... | The field... |
|---|---|
| Types `1012345678` or `01012345678` | Reads it as a number of the chosen country |
| Pastes `+20 (10) 1234-5678` | Switches to Egypt and fills `1012345678` |
| Pastes `0020 101 234 5678` | The same: `00` is read as `+` |
| Types digits in Arabic (`٠١٠١٢٣٤٥٦٧٨`) | Converts them to ASCII digits |
| Pastes a `+1 204…` number | Finds Canada, not the United States: the whole number decides |
| Pastes a number from an excluded country | Keeps it and says the country is not accepted |
| Taps the country button | Opens a searchable list: a sheet on narrow windows, a dialog on wide ones |
| Searches the list | Finds the country however it is spelled: see [Search in the picker](#search-in-the-picker) |

## Choose the countries

`include` and `exclude` control which numbers are accepted in the picker,
paste, and validation. To hide a choice without rejecting its numbers, use
`hidden` instead.

<!-- snippet: selection -->
```dart
const selection = MRECountrySelection(
  include: {'SA', 'AE', 'KW', 'QA', 'BH', 'OM'},
  favorites: ['SA', 'AE'],
  initial: 'SA',
);

final field = MREPhoneFormField(selection: selection);
```

Or exclude some:

<!-- snippet: exclude -->
```dart
final field = MREPhoneFormField(
  selection: const MRECountrySelection(exclude: {'IL'}),
);
```

Give either `include` or `exclude`, not both. `favorites` are pinned at the
top of the picker. `initial` is the country a new field starts with; without
it the field uses the device country when it is accepted, then the first
favorite, then the first accepted country.

Hide a country from the picker (including favorites) without changing its
validation, the current selection, saved numbers or autofill:

<!-- snippet: hidden -->
```dart
final field = MREPhoneFormField(
  selection: const MRECountrySelection(hidden: {'CA'}),
);
```

Use uppercase ISO codes. For more complex dynamic criteria,
`countryPickerFilter: (country) => ...` filters the picker alone. It combines
with `hidden`; neither overrides `exclude`.

## Optional language packs

English country names and field messages are built in. Import only the country
names and phone messages your app supports:

```dart
import 'package:mre_fields/country_names/ar.dart';
import 'package:mre_fields/phone_localizations/ar.dart';
```

<!-- snippet: optional_locale -->
```dart
final field = Theme(
  data: ThemeData(
    extensions: const [MREFieldsTheme(strings: mrePhoneStringsAr)],
  ),
  child: MREPhoneFormField(countryNameBuilder: mreCountryNameAr),
);
```

The `country_names/` directory has 144 opt-in CLDR locale libraries. Untranslated
entries fall back to English. Optional phone-message libraries are available for
Arabic, French, Spanish, German, Portuguese, Turkish, Hindi and Chinese; English
is built in. Their other non-phone messages keep the English defaults. Use
`copyWith` or your own `MREFieldsStrings` to translate or override any message.
For any additional locale, pass a `countryNameBuilder` using your own ISO-to-name
map and provide your own `MREFieldsStrings`.

Each locale is a separate Dart library: unimported locale files are not part of
the application's import graph. The package download contains the generated
source files. Country names are derived from Unicode CLDR; see
`UNICODE-LICENSE.txt` and `tool/generate_country_names.mjs`.

The dial control and digits remain on the left in both RTL and LTR layouts;
the surrounding labels, errors and picker use the host's direction.

## Late default countries

When an initial country is loaded asynchronously, opt in to follow its changes
only until the user focuses, edits, selects a country, or provides a number:

<!-- snippet: follow_initial -->
```dart
final field = MREPhoneFormField(
  initialCountry: country,
  followInitialCountry: true,
);
```

`onInitialCountryChanged` reports an automatic update, useful when a form keeps
an external dirty-state baseline. Existing international controller values are
restored and normalized without replacing the user's number.

## Read the number

`MREPhoneNumber` splits what was typed. It works without any widget.

<!-- snippet: parse -->
```dart
final number = MREPhoneNumber.parse('+20 101 234 5678');

final country = number.country!.name; // 'Egypt'
final e164 = number.e164; // '+201012345678'
final nice = number.international; // '+20 10 12345678'
final valid = number.isValid; // true
```

Numbers without a dial code need a country:

<!-- snippet: national -->
```dart
final egypt = MRECountries.byIsoCode('EG')!;
final number = MREPhoneNumber.parse('010 1234 5678', defaultCountry: egypt);

final e164 = number.e164; // '+201012345678'
```

## Why a number is not valid

When `isValid` is false, `error` says why. The field shows the message and you
can show your own.

| `MREPhoneError` | Meaning |
|---|---|
| `empty` | Nothing was entered |
| `tooShort` | Fewer digits than any number of the country has |
| `tooLong` | More digits than any number of the country has |
| `invalid` | The length fits but the number matches no pattern |
| `unknownCountry` | The dial code after the plus belongs to no country |
| `countryNotAllowed` | The number is from a country the selection does not accept |
| `missingCountry` | A national number and no country to read it in |
| `typeNotAllowed` | Valid for the country, but outside `allowedTypes` |

<!-- snippet: error -->
```dart
final number = MREPhoneNumber.parse(
  typed,
  defaultCountry: MRECountries.byIsoCode('EG'),
);

final error = number.error; // null, or tooShort, tooLong, invalid, ...
```

## Translate it

Country names, the picker texts and every error message can be in your
language. Names come from `countryNameBuilder` (English is the fallback). Error
messages come from `MREFieldsStrings`, registered once on your theme.

<!-- snippet: translate -->
```dart
final field = MREPhoneFormField(
  labelText: 'رقم الهاتف',
  countryNameBuilder: (country) =>
      arabicNames[country.isoCode] ?? country.name,
  pickerTitle: 'اختر الدولة',
  pickerSearchHint: 'ابحث عن دولة أو رمز',
);

// The error messages come from MREFieldsStrings, registered once in the theme:
const strings = MREFieldsStrings(
  validation: MREValidationStrings(requiredField: 'اكتب رقم الهاتف'),
  phoneTooShort: 'الرقم قصير',
  phoneInvalid: 'رقم غير صحيح',
);
```

Get the message for an error yourself:

<!-- snippet: messages -->
```dart
const strings = MREFieldsStrings();
final message = strings.phoneError(error); // 'The phone number is too short'
```

## Use it in a form

<!-- snippet: form -->
```dart
final form = Form(
  key: formKey,
  child: MREPhoneFormField(labelText: 'Phone number', required: true),
);
```

Without a parent `Form`, pass `fieldKey` and call
`fieldKey.currentState!.validate()`.

## Validate any field

The same validation works in a plain `TextFormField`:

<!-- snippet: validator -->
```dart
final field = TextFormField(
  keyboardType: TextInputType.phone,
  validator: MREPhoneValidators.valid(
    country: MRECountries.byIsoCode('EG'),
    selection: const MRECountrySelection(include: {'EG', 'SA'}),
  ),
);
```

## Read and set the number from code

<!-- snippet: controller -->
```dart
// Create the controller in initState and dispose it in dispose.
final field = MREPhoneFormField(controller: controller, labelText: 'Phone');

controller.setNumber('+966 50 123 4567'); // sets the country and the digits
final number = controller.number(); // an MREPhoneNumber
```

The controller notifies when the **country** changes. Listen to
`controller.text` for typing.

## Countries

<!-- snippet: countries -->
```dart
final egypt = MRECountries.byIsoCode('EG')!;
final dial = egypt.dialCodeWithPlus; // '+20'
final flag = egypt.flag; // 🇪🇬
final sharing = MRECountries.byDialCode('+1'); // United States, Canada, ...
```

A dial code can belong to several countries, so the ISO code is the key: two
countries are equal when their ISO codes are.

## Search in the picker

The search box finds a country by what the user knows, not by how it is spelled:

| The user types | Finds |
|---|---|
| `aland`, `cote d'ivoire`, `curacao` | Åland, Côte d’Ivoire, Curaçao |
| `الامارات`, `افغانستان` | الإمارات, أفغانستان |
| `مصر` | مَصْر, with its vowel marks |
| `arab united` | United Arab Emirates: every word counts, in any order |
| `+٩٧١`, `971`, `AE` | The United Arab Emirates, by dial code or ISO code |
| `egypt` while the names are in Arabic | مصر: the English name always matches too |

The rule is `mreFoldSearchText`, the same function you can use for your own
lists: see the [functions guide](functions.md).

## The picker on its own

<!-- snippet: picker -->
```dart
final country = showMRECountryPicker(
  context,
  countries: MRECountries.all,
  favorites: [MRECountries.byIsoCode('EG')!],
);
```

`MRECountryPickerBody` is the list without the sheet or dialog, if you want to
put it in your own page.

## Example hints, live grouping and line types

Show the selected country's example number when empty, group digits as the user
types, and restrict accepted lines to specific `MREPhoneType`s:

<!-- snippet: as_you_type -->
```dart
final field = MREPhoneFormField(
  labelText: 'Mobile number',
  useCountryExampleHint: true,
  formatAsYouType: true,
  allowedTypes: const {MREPhoneType.mobile},
);
```

## How the numbers are checked

The rules come from the libphonenumber data through the
[phone_numbers_parser](https://pub.dev/packages/phone_numbers_parser) package:
length and pattern for 245 countries and regions. The package hides it behind
`MREPhoneNumber`, so your code does not depend on it.

## Country detection while typing

Typing `+20` or `0020` immediately selects Egypt, even before the rest of the
number is valid. Country detection and validation are independent. Shared dial
codes such as `+1` initially use the parser's provisional region and can change
as more digits identify the destination (for example, Canada).

Unambiguous typed calling codes are split as soon as they are recognized.
A shared calling code stays in the editor until the number is valid so the
destination can still be refined. A pasted number is split immediately. Unknown or excluded countries
do not replace the current selection. `onCountryChanged` fires only on a real
country change.

The dial button listens only to country changes. Repeated reads of the same
controller text, country and country selection reuse the parsed result, including
form validation reads. Text beginning with `+` or `00` is validated as an
international number even while its prefix is visible in the editor.

# Changelog

## [0.5.0] - 2026-12-01

### Added
- **Phone enhancements.** `MREPhoneType` and `MREPhoneError.typeNotAllowed` to
  restrict accepted lines (for example `{MREPhoneType.mobile}`),
  `MREPhoneNumber.types`, `MREPhoneNumber.nsnFormatted`,
  `MRECountry.exampleNumber`, `MREPhoneAsYouTypeFormatter`, and
  `useCountryExampleHint` / `formatAsYouType` / `allowedTypes` on
  `MREPhoneField` and `MREPhoneFormField`.
- **Amount fields.** `MREAmountField`, `MREAmountFormField`,
  `MREAmountController`, `MREAmountValue` (with exact `BigInt` `minorUnits`),
  `MREAmountError`, `MREAmountInputFormatter` and `MREAmountValidators` with
  live thousands grouping, Arabic-Indic/Persian digits, and LTR digit order.
- **OTP verification fields.** `MREOtpField`, `MREOtpFormField`, `MREOtpMode`,
  `MREOtpInputFormatter` and `mreNormalizeOtpInput` with `AutofillHints.oneTimeCode`,
  full-code paste, always-LTR cells inside RTL layouts, and responsive cell
  sizing.
- **Password fields.** `MREPasswordField`, `MREPasswordFormField` and
  `MREPasswordVisibilityButton` with visibility toggling, LTR direction lock,
  and live hardware Caps Lock warnings.
- **Text & attachment enhancements.** `MREDebouncer` and `onChangedDebounced` /
  `debounceDuration` on `MRETextField` and `MRETextFormField`; `ArrowUp` /
  `ArrowDown` / `Enter` / `Escape` keyboard navigation for `MRESuggestionBar`;
  and image drag-and-drop (`MREImagePasteBehavior.enableDrop`) across platforms.
- **Slim sub-exports.** `package:mre_fields/direction.dart`, `text.dart`,
  `phone.dart`, `amount.dart`, `otp.dart` and `password.dart` so apps can import
  only the slice they use without pulling phone/country metadata into text-only
  bundles.

## [0.4.2] - 2026-12-01

### Changed
- `MREPhoneNumber.national` now includes the country's national prefix when it
  has one (`010 12345678` for Egypt), matching `libphonenumber` and
  `phone_numbers_parser` 9.2. `MREPhoneNumber.nationalNumber` remains the raw
  digits without the prefix (`1012345678`).

### Fixed
- Update `phone_numbers_parser` to `^9.2.4` and `pasteboard` to `^0.6.2`, and
  replace the deprecated `PhoneNumber.formatNsn` calls with
  `PhoneNumber.format`, fixing `flutter analyze` in CI and restoring full
  pub.dev static analysis points.

## [0.4.1] - 2026-11-24

### Added
- `mreFoldSearchText` folds text for a forgiving search: it ignores case and
  accents, drops Arabic vowel marks and tatweel, unifies the Arabic letters
  people type interchangeably (alef forms, yeh forms, teh marbuta) and turns
  Arabic-Indic and Persian digits into ASCII digits.
- A guide section on using the fields in an app that still uses
  `package:flutter/material.dart`: the localization delegates and the theme
  wrapper it needs (see `doc/theme.md`).

### Changed
- The country search of `MRECountryPickerBody`, `showMRECountryPicker`,
  `MREPhoneField` and `MREPhoneFormField` now uses `mreFoldSearchText`: `aland`
  finds Åland, `الامارات` finds `الإمارات`, `+٩٧١` finds the United Arab
  Emirates. It matches every word in any order (`arab united`), and still
  matches the English name when `nameBuilder` or `countryNameBuilder` shows
  another language.
- CI uses the current `actions/checkout` and `actions/setup-java`.

## [0.4.0] - 2026-11-17

### Breaking
- Move to the standalone `material_ui` package. `MREFieldsTheme` now extends
  `material_ui`'s `ThemeExtension`, so apps must replace
  `package:flutter/material.dart` with `package:material_ui/material_ui.dart`
  (run `dart fix --apply --code=migrate_design_widgets`). Without it,
  `ThemeData(extensions: [MREFieldsTheme()])` reports "The element type
  'MREFieldsTheme' can't be assigned to the list type 'ThemeExtension<dynamic>'".
- Raise the minimum to Flutter 3.47.0 and Dart 3.13.0, which `material_ui` needs.

### Changed
- Update `pasteboard` to 0.6.1, `phone_numbers_parser` to 9.0.29 and `web` to 1.1.2.
- Use private named parameters (`this._field`) where Dart 3.13 lints for them.
- CI "Minimum Flutter" job now runs on 3.47.0.

## [0.3.3] - 2026-10-04

### Fixed
- Update `phone_numbers_parser` to 9.0.28 and use its non-deprecated
  `metadataLengthsByIsoCode` API, so `flutter analyze` passes in CI.
- Declare Android, iOS, web, Windows, macOS and Linux support for pub.dev.

## [0.3.2] - 2026-10-04

### Added
- Optional `MREImageAttachmentPaste.showCounter` inside the field. Custom
  attachment builders receive `maxImages` and `isAtLimit`, including when empty.

### Changed
- Scope `MREPhoneField` country updates to the dial button and reuse
  `MREPhoneController.number` parsing for unchanged text, country and selection.

## [0.3.1] - 2026-10-04

### Fixed
- Recognized international dial codes update the selected country during typing,
  independently of number validity. Shared codes are refined as digits arrive.
- `onCountryChanged` is emitted only when the selected ISO country changes.


## [0.3.0] - 2026-10-04

### Added
- Ordinary `MRETextField` and `MREPhoneField` inputs paired with explicit
  `MRETextFormField` and `MREPhoneFormField` form widgets. Phone forms save a
  structured number and reset both country and digits; phone inputs accept decoration.
- Unicode 17.0.0 direction data for all writing systems, a reproducible generator
  and its Unicode license.
- Custom in-field image presentation through `MREImageAttachmentPaste.builder`.

### Changed
- Image thumbnails now share the input border and appear above the text.

### Fixed
- Weak/neutral punctuation and combining marks no longer override text direction.
- Decode supplementary characters correctly and skip isolated content.
- Read-only/disabled input blocks suggestions and image mutations while preserving viewing.
- Pending image replacement follows image identity; stale handlers and stopped web reads are ignored.
- Preserve the default text selection menu when image paste is disabled.

### Breaking
- Form-only arguments moved from `MRETextField`/`MREPhoneField` to their
  `*FormField` counterparts. Migrate existing form uses to those names.
- Phone form keys now use `FormFieldState<MREPhoneNumber>`.
- Custom `MREImagePasteScope` builders place `hooks.attachments` themselves;
  the scope no longer appends a strip below the input.


All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-10-01

### Added

- **Phone number field.** `MREPhoneField` checks the number for every country (245 countries and regions) and says what is wrong: too short, too long, not valid for the country, unknown dial code, country not accepted.
  - Paste `+20 (10) 1234-5678` or `0020 101 234 5678` and the country switches to Egypt and the digits fill in. A number that shares a dial code finds the right country: `+1 204…` is Canada, `+1 212…` is the United States.
  - Arabic, Persian and full-width digits are converted to ASCII digits as the user types.
  - Choose the countries: accept only some (`include`), drop some (`exclude`), pin favorites to the top of the picker, set the starting country. One selection controls the picker, the paste detection and the validation.
  - A searchable country picker with flags, names, ISO codes and dial codes. It opens as a draggable sheet on narrow windows and as a dialog with a maximum width on wide ones.
  - Everything can be translated: country names with `countryNameBuilder`, the picker texts and the seven error messages through `MREFieldsStrings`.
- **Phone numbers without a widget.** `MREPhoneNumber.parse` and `MREPhoneNumber.national` give the country, the digits, `e164`, the national and international formats, and the reason a number is invalid. `MREPhoneValidators.valid` validates any `TextFormField`. `MRECountries` looks countries up by ISO code or dial code.
- `MREPhoneController` to read or set the number from code, `MRECountryPickerBody` and `showMRECountryPicker` to use the picker alone.

### Changed

- Works on Flutter 3.38.1 and newer (Dart 3.10). The SDK constraint was `^3.12.0`, which needed Flutter 3.44. The test suite passes on 3.38.1, on the latest stable and on beta.
- `meta` is loosened to `^1.15.0` so it resolves with the version each Flutter pins.

## [0.1.1] - 2026-10-01

### Changed

- README rewritten: why to use the package, install, quick start, what to use for each need, platform support and questions.
- The pub.dev Example tab shows a full walkthrough (`example/example.md`) instead of three lines of `main.dart`.
- The API reference landing page lists the guides, and README and example code is copied from tested snippets.

## [0.1.0] - 2026-10-01

### Added

- **Text that follows its language.** `MRETextField` and `MREAutoText` read the first word that has a letter and switch between right to left and left to right as the user types. Digits and symbols before it are skipped, so `123 مرحبا` is right to left. Every right-to-left script works: Arabic, Hebrew, Persian, Urdu and more.
- **Direction and alignment for the widgets you already have.** `Text.autoDirection()`, `Text.autoAlign()` and `Widget.withTextDirection()`.
- **Paste images into a field.** `MREImageAttachmentPaste` keeps pasted images under the field with open, remove and replace; `MREImageCallbackPaste` hands each image to your code. Size, type and count limits, and a reason for every rejected image. Images arrive through the paste shortcut, the browser paste event, the selection menu and the Android keyboard.
- **One theme for every field.** Register `MREFieldsTheme` once for radius, padding and breakpoints, and `MREFieldsStrings` for every text. A widget parameter beats the theme for one field.
- **A text field with suggestions and select on focus**, with the parameters of `TextFormField`, usable in a `Form`.
- **The rules without a widget.** `detectTextDirection`, `safeDisplayText` (removes characters that make Flutter throw), `mreFilterSuggestions`, `mreSniffImageMimeType`, `MREAttachmentsController`, and `MREImagePasteScope` to give any `TextField` image paste.
- An example app for every platform and `@MREPreview()` to preview any widget in light, dark, right to left, large text, narrow and wide layouts.

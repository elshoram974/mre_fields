# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.9.0] - 2026-12-20

### Breaking
- `required` now defaults to `false` everywhere: `MREAmountFormField`,
  `MREPasswordFormField`, `MREOtpFormField`, `MREPhoneFormField`, and the
  headless validators (`MREValidators.email/url/...`, `MREAmountValidators`,
  `MREOtpValidators`, `MREPasswordValidators`, `MREPhoneValidators`). It was
  `true`. An empty value is valid unless the app says otherwise, as with
  Flutter's own `TextFormField`. To keep the old behavior, pass `required: true`.
- One message for an empty required field. `MREFieldsStrings.amountEmpty`,
  `phoneEmpty`, `otpEmpty` and `passwordEmpty` are removed; every empty error
  now uses `MREFieldsStrings.validation.requiredField`. Move your translated
  text there. The optional phone locale files no longer set `phoneEmpty`.
- `MREFieldsTheme.strings` is now optional. Reading it still gives English when
  nothing was set, but fields now take the built-in texts of the current
  locale (see Added).

### Added
- Built-in translations: English and Arabic (`MREFieldsTranslations`). Every
  field, the clear and password buttons, the image tooltips, the country picker
  and the password checklist read the language from the app's `Localizations`
  through `MREFieldsTheme.of`, with no setup and no delegate. Unsupported
  languages fall back to English. A `strings` value on the theme or a widget
  parameter still wins. Use `MREFieldsTranslations.arabic.copyWith(...)` to
  change a few texts. Headless validators have no context: pass `strings:`.
- `required` and `requiredMessage` on `MRETextFormField`, with the message in
  the language of the app. The `validator` you pass still runs after it.

### Fixed
- `test/architecture_test.dart` compared paths with `\` and `/` on Windows and
  failed the barrel check.

## [0.8.3] - 2026-12-15

### Changed
- Release notes of 0.8.2 rewritten to describe the hint direction fix in full.
  No code changes.

## [0.8.2] - 2026-12-15

### Fixed
- The hint text follows the direction of its own language, not the direction
  of the field. Before, a fixed left-to-right field (email autofill, phone,
  amount, password with `lockLtrDirection`) always drew its hint on the left,
  even when the hint was Arabic. Now an Arabic hint sits on the right while the
  typed text keeps the field's fixed direction. This applies to `MRETextField`,
  `MRETextFormField`, `MREPhoneField`, `MREAmountField` and `MREPasswordField`.
- An empty field with only a hint takes the direction of the hint. As soon as
  the user types, the first strong letter of the text decides again. An explicit
  `textDirection` or an `autofillKind` default (such as email) is still kept.
- A fixed `TextAlign.left` or `TextAlign.right` no longer drags a hint of the
  other direction to the wrong side while the field is empty. The alignment
  returns once text is typed.
- `MREPhoneField` no longer forces `hintTextDirection` to left-to-right. A
  `hintTextDirection` set in `decoration` still wins.
- The hint direction is also kept when image attachments are shown inside the
  field (collapsed decoration).

## [0.8.1] - 2026-12-10

### Fixed
- Scrolling country choices keeps the search input in place. The picker makes
  room for results on short screens with the keyboard open or large text.
  The sheet's handle and backdrop still dismiss it.

## [0.8.0] - 2026-12-03

### Added
- `MRECountrySelection.hidden` and `countryPickerFilter` hide picker entries
  without restricting accepted numbers, stored selections or autofill.
- Optional country-name libraries for 144 Unicode CLDR locales; import only the
  languages needed. Optional phone-message packs cover Arabic, French, Spanish,
  German, Portuguese, Turkish, Hindi and Chinese, alongside built-in English.
- `followInitialCountry` and `onInitialCountryChanged` let an untouched phone
  form follow late default-country changes while preserving edited values.

### Changed
- Restore international values supplied by phone controllers and split
  unambiguous calling codes as they are typed. Shared calling codes stay intact
  until the destination is confirmed.
- `MREPhoneController.setNumber` preserves excluded international numbers and
  the selected country, allowing validation to report the rejection.

### Breaking
- Phone inputs now place their dial control and align digits on the physical
  left in both RTL and LTR layouts. Country pickers, labels and errors follow
  the surrounding text direction.

## [0.7.0] - 2026-12-01

### Added
- **Custom validation presentation (`errorBuilder`, `showErrorText`, `showErrorBorder`).**
  - Added `MREFieldErrorBuilder` on `MREFieldsTheme.errorBuilder` (app-wide) and
    on every field and form field (`MRETextField`, `MRETextFormField`,
    `MREPhoneField`, `MREPhoneFormField`, `MREAmountField`, `MREAmountFormField`,
    `MREOtpField`, `MREOtpFormField`, `MREPasswordField`, `MREPasswordFormField`)
    so apps can render custom error banners, pills, or rows while keeping input
    error borders intact.
  - Added `showErrorText` and `showErrorBorder` flags across all fields so apps
    can hide the built-in Material error caption (and optionally the red border)
    when displaying validation errors elsewhere.
- **Validation & rule-evaluation callbacks (`onValidationChanged`, `onEvaluationChanged`, `checklistBuilder`).**
  - Added `onValidationChanged` (`ValueChanged<String?>?`) on all `*FormField`
    widgets (`MRETextFormField`, `MREPhoneFormField`, `MREAmountFormField`,
    `MREOtpFormField`, `MREPasswordFormField`) to stream live validation error
    changes (`null` when valid) into BLoCs, Cubits, or external banners.
  - Added `MREPasswordEvaluation`, `MREPasswordRuleStatus`, and
    `MREPasswordChecklistBuilder` (`checklistBuilder` on `MREPasswordFormField`
    and `builder` on `MREPasswordChecklist`, plus `onEvaluationChanged`) exposing
    per-rule satisfaction and `0.0..1.0` `progress` for custom strength meters.
- **Headless validation outside fields.**
  - Added `MREValidators.isEmail`, `MREValidators.isUrl`, `MREValidators.check`,
    and `MREValidators.checkAll` for direct validation in BLoCs, Cubits,
    services, or tests with no widget on screen.
  - Added `MREPhoneValidators.check`, `MREAmountValidators.check`,
    `MREOtpValidators.validate`, `MREPasswordValidators.check`, and
    `MREPasswordValidators.evaluate` so every domain validator works standalone
    outside `mre_fields` widgets.

## [0.6.0] - 2026-12-01

### Added
- **Zero-permission OTP SMS autofill (Android, iOS & Web).**
  - Ships a lightweight native Android plugin (`MREFieldsPlugin`) backed by
    Google Play Services **SMS User Consent API**
    (`com.google.android.gms:play-services-auth-api-phone`). When an SMS arrives
    while `MREOtpField` or `MREOtpFormField` is waiting for digits, Android
    displays the system *"Allow `<App>` to read the message below and enter the
    code?"* sheet — requiring **no `READ_SMS` permission** and **no 11-character
    app hash** in the SMS body.
  - Web support via the browser **WebOTP API**
    (`navigator.credentials.get({ otp: { transport: ['sms'] } })`) with automatic
    `AbortController` cleanup on dispose or completion.
  - iOS and Android keyboard one-tap autofill via an `AutofillGroup` +
    `AutofillHints.oneTimeCode` backing input.
  - `enableSmsAutofill` (default `true`), `smsSenderPhoneNumber`, and injectable
    `MRESmsOtpReader` / `MREPlatformSmsOtpReader` on `MREOtpField` and
    `MREOtpFormField`, plus standalone `mreExtractOtpFromSms` (handling ASCII,
    Arabic-Indic `٠-٩`, Persian `۰-۹`, and full-width digits) and
    `MREOtpValidators` / `MREOtpError` / `MREOtpErrorText`.
- **Password creation rules, live checklist & confirmation.**
  - `MREPasswordRules` (including `MREPasswordRules.strong`) checks `minLength`,
    `maxLength`, uppercase, lowercase, digits, symbols, whitespace, common
    breached passwords (`mreCommonPasswords`), and user `identity` tokens (such
    as name or email).
  - `MREPasswordChecklist` renders live requirement rows beneath
    `MREPasswordField` and `MREPasswordFormField` when `showChecklist: true`.
  - `isNewPassword` switches autofill to `AutofillHints.newPassword`, and
    `confirmOf` + `MREPasswordValidators` validate password confirmation fields.
- **General-purpose validators & OS autofill presets across all fields.**
  - `MREValidators` (`required`, `email`, `url`, `minLength`, `maxLength`,
    `length`, `pattern`, `match`, `all`) and localizable `MREValidationStrings`
    (wired into `MREFieldsStrings.validation`), plus slim entrypoint
    `package:mre_fields/validation.dart`.
  - `MREAutofillKind` (`email`, `username`, `newUsername`, `name`, `givenName`,
    `familyName`, `organization`, `streetAddress`, `city`, `region`,
    `countryName`, `postalCode`, `url`, `creditCardNumber`) on `MRETextField`
    and `MRETextFormField`, `MREAutofillScope`, and `mreFinishAutofill`.
  - Default platform autofill hints on `MREPhoneField` / `MREPhoneFormField`
    (`telephoneNumberNational` + `telephoneNumber`) and `MREAmountField` /
    `MREAmountFormField` (`transactionAmount`).
- **Animated demos & example showcase.** Recorded `doc/images/amount-field.gif`,
  `otp-field.gif`, `password-field.gif` (with live strength checklist), and
  refreshed `phone-field.gif`, plus interactive `AmountSection`, `OtpSection`,
  and `PasswordSection` in `example/`.

## [0.5.0] - 2026-12-01

### Added
- **Amount and currency fields.** `MREAmountField` and `MREAmountFormField`
  format numeric and monetary input live with thousands grouping, configurable
  `decimalDigits` (`0` for integers, `2` for cents/piastres, `3` for KWD/BHD/JOD),
  Arabic-Indic (`٠-٩`) and Persian (`۰-۹`) digit normalization, currency
  prefix/suffix slots, and always-LTR digit order inside both LTR and RTL
  interfaces.
  - `MREAmountValue.parse` validates input without a widget, reports structured
    `MREAmountError` reasons (`empty`, `invalid`, `negativeNotAllowed`,
    `zeroNotAllowed`, `belowMinimum`, `aboveMaximum`, `tooManyDecimals`), and
    computes exact `BigInt` `minorUnits` without floating-point rounding drift.
  - `MREAmountController`, `MREAmountInputFormatter`, `MREAmountValidators`,
    `MREAmountErrorText`, `mreNormalizeAmountInput`, `mreNormalizeAmountStrict`
    and `mreFormatNormalizedAmount` work standalone in custom fields.
- **OTP and PIN verification fields.** `MREOtpField` and `MREOtpFormField`
  render segmented verification cells backed by a single input so platform SMS
  autofill (`AutofillHints.oneTimeCode`), full-code paste, Arabic/Persian digits,
  and keyboard navigation work reliably. Cells always lay out left to right even
  inside RTL layouts and shrink automatically on narrow screens. Includes
  `MREOtpMode` (`digitsOnly`, `alphanumeric`), `MREOtpInputFormatter` and
  `mreNormalizeOtpInput`.
- **Password fields.** `MREPasswordField`, `MREPasswordFormField` and
  `MREPasswordVisibilityButton` provide built-in show/hide toggling alongside
  the clear button, left-to-right direction lock inside RTL apps, `minLength`
  validation, and live hardware Caps Lock warnings on desktop and web.
- **Phone hints, live grouping and line-type filtering.**
  - `useCountryExampleHint` on `MREPhoneField` and `MREPhoneFormField` shows an
    example number for the selected country when `hintText` is omitted, and
    `MRECountry.exampleNumber` exposes the same data in code.
  - `formatAsYouType` and standalone `MREPhoneAsYouTypeFormatter` group national
    digits as the user types while keeping cursor position stable across
    insertions and separator backspaces.
  - `MREPhoneType`, `allowedTypes` and `MREPhoneError.typeNotAllowed` restrict
    accepted lines (such as `{MREPhoneType.mobile}`) across `MREPhoneField`,
    `MREPhoneFormField`, `MREPhoneController`, `MREPhoneNumber.parse`,
    `MREPhoneNumber.national` and `MREPhoneValidators.valid`.
  - `MREPhoneNumber.types` reports all matched line types, and
    `MREPhoneNumber.nsnFormatted` formats the national significant number
    without the national prefix.
- **Text field debouncing, keyboard suggestions and image drop.**
  - `MREDebouncer` plus `onChangedDebounced` and `debounceDuration` on
    `MRETextField` and `MRETextFormField` coalesce rapid edits and cancel
    pending timers automatically on dispose or lock.
  - `ArrowUp` / `ArrowDown`, `Enter` and `Escape` navigate, select and dismiss
    `MRESuggestionBar` items (`highlightedIndex`).
  - `MREImagePasteScope` and `MREImagePasteBehavior` (`enableDrop: true` by
    default) accept dragged `MREPastedImage`s, raw image `Uint8List` payloads,
    and browser image files on the web through the same validation and limit
    rules as paste.
  - `obscuringCharacter` pass-through on `MRETextField` and `MRETextFormField`.
- **Localizable messages on `MREFieldsStrings`.** Added `phoneTypeNotAllowed`,
  `amountEmpty`, `amountInvalid`, `amountNegativeNotAllowed`,
  `amountZeroNotAllowed`, `amountBelowMinimum`, `amountAboveMaximum`,
  `amountTooManyDecimals`, `otpEmpty`, `otpIncomplete`, `showPasswordTooltip`,
  `hidePasswordTooltip`, `capsLockActive`, `passwordEmpty` and
  `passwordTooShort`.
- **Slim sub-exports.** Added `package:mre_fields/direction.dart`, `text.dart`,
  `phone.dart`, `amount.dart`, `otp.dart` and `password.dart` so apps can import
  only the slice they need without bundling unrelated widgets or country
  metadata.

## [0.4.2] - 2026-12-01

### Changed
- `MREPhoneNumber.national` now includes each country's national prefix where
  `libphonenumber` defines one (for example `010 12345678` in Egypt,
  `06 11 22 33 44` in France, or `202-555-0119` in the United States where none
  applies), matching `phone_numbers_parser` 9.2 across all 245 regions.
  `MREPhoneNumber.nationalNumber` remains the raw digits without the prefix.

### Fixed
- Update `phone_numbers_parser` to 9.2.4 and `pasteboard` to 0.6.2, and replace
  the deprecated `PhoneNumber.formatNsn` calls with `PhoneNumber.format`, fixing
  `flutter analyze` in CI and restoring full pub.dev static analysis points.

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

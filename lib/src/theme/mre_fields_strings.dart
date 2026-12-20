import 'package:flutter/foundation.dart';

import 'mre_validation_strings.dart';

/// Texts shown by the fields. English by default. English and Arabic are built
/// in ([MREFieldsTranslations]) and picked from the app locale when
/// [MREFieldsTheme.strings] is not set. Phone-message translations for more
/// languages are in the optional `phone_localizations/` imports.
///
/// Replace the texts for another language:
///
/// {@example /doc/snippets/theme.dart#strings}
///
/// Order of priority: a widget parameter, then [MREFieldsTheme.strings], then
/// the English default.
///
/// {@category Theme}
@immutable
class MREFieldsStrings {
  /// Creates a set of field strings. Omitted values keep their English default.
  const MREFieldsStrings({
    this.clearTooltip = 'Clear',
    this.countryPickerTitle = 'Select country',
    this.countrySearchHint = 'Search country or code',
    this.noCountriesFound = 'No countries found',
    this.removeImageTooltip = 'Remove image',
    this.replaceImageTooltip = 'Replace image',
    this.closeViewerTooltip = 'Close',
    this.pasteImageLabel = 'Paste image',
    this.attachedImageLabel = 'Attached image',
    this.phoneTooShort = 'The phone number is too short',
    this.phoneTooLong = 'The phone number is too long',
    this.phoneInvalid = 'This is not a valid phone number',
    this.phoneUnknownCountry = 'Unknown country code',
    this.phoneCountryNotAllowed = 'Numbers from this country are not accepted',
    this.phoneMissingCountry = 'Choose a country',
    this.phoneTypeNotAllowed = 'This phone number type is not accepted',
    this.amountInvalid = 'Enter a valid amount',
    this.amountNegativeNotAllowed = 'Negative amounts are not allowed',
    this.amountZeroNotAllowed = 'Amount must be greater than zero',
    this.amountBelowMinimum = 'Amount is below the minimum',
    this.amountAboveMaximum = 'Amount exceeds the maximum',
    this.amountTooManyDecimals = 'Too many decimal places',
    this.otpIncomplete = 'Enter the full verification code',
    this.showPasswordTooltip = 'Show password',
    this.hidePasswordTooltip = 'Hide password',
    this.capsLockActive = 'Caps Lock is on',
    this.passwordTooShort = 'Password is too short',
    this.otpInvalid = 'The code contains invalid characters',
    this.validation = const MREValidationStrings(),
  });

  /// Tooltip and semantics label of the clear button.
  final String clearTooltip;

  /// Title of the country picker.
  final String countryPickerTitle;

  /// Hint of the country picker search field.
  final String countrySearchHint;

  /// Text shown when the country search has no result.
  final String noCountriesFound;

  /// Tooltip and semantics label of the remove button on a pasted image.
  final String removeImageTooltip;

  /// Tooltip and semantics label of the replace button on a pasted image.
  final String replaceImageTooltip;

  /// Tooltip and semantics label of the close button in the image viewer.
  final String closeViewerTooltip;

  /// Label of the "paste image" item in the text selection menu.
  final String pasteImageLabel;

  /// Semantics label of an attached image thumbnail.
  final String attachedImageLabel;

  /// Error when a phone number has too few digits.
  final String phoneTooShort;

  /// Error when a phone number has too many digits.
  final String phoneTooLong;

  /// Error when a phone number does not match the country's patterns.
  final String phoneInvalid;

  /// Error when the dial code belongs to no country.
  final String phoneUnknownCountry;

  /// Error when the number is from a country the field does not accept.
  final String phoneCountryNotAllowed;

  /// Error when no country was chosen.
  final String phoneMissingCountry;

  /// Error when the phone number is valid for the country, but not one of the
  /// accepted number types.
  final String phoneTypeNotAllowed;

  /// Error when the entered text is not a valid amount.
  final String amountInvalid;

  /// Error when a negative amount was entered and `allowNegative` is false.
  final String amountNegativeNotAllowed;

  /// Error when `0` was entered and `allowZero` is false.
  final String amountZeroNotAllowed;

  /// Error when the amount is less than `min`.
  final String amountBelowMinimum;

  /// Error when the amount is greater than `max`.
  final String amountAboveMaximum;

  /// Error when the amount has more fractional digits than `decimalDigits`.
  final String amountTooManyDecimals;

  /// Error when fewer characters than the code length were entered.
  final String otpIncomplete;

  /// Tooltip and screen-reader label of the "show password" button.
  final String showPasswordTooltip;

  /// Tooltip and screen-reader label of the "hide password" button.
  final String hidePasswordTooltip;

  /// Warning shown when hardware Caps Lock is active in a password field.
  final String capsLockActive;

  /// Error when a password is shorter than `minLength`.
  final String passwordTooShort;

  /// Error when an OTP contains characters outside its accepted mode.
  final String otpInvalid;

  /// Messages of the general validators and the password rules.
  final MREValidationStrings validation;

  /// Returns a copy with the given values replaced.
  MREFieldsStrings copyWith({
    String? clearTooltip,
    String? countryPickerTitle,
    String? countrySearchHint,
    String? noCountriesFound,
    String? removeImageTooltip,
    String? replaceImageTooltip,
    String? closeViewerTooltip,
    String? pasteImageLabel,
    String? attachedImageLabel,
    String? phoneTooShort,
    String? phoneTooLong,
    String? phoneInvalid,
    String? phoneUnknownCountry,
    String? phoneCountryNotAllowed,
    String? phoneMissingCountry,
    String? phoneTypeNotAllowed,
    String? amountInvalid,
    String? amountNegativeNotAllowed,
    String? amountZeroNotAllowed,
    String? amountBelowMinimum,
    String? amountAboveMaximum,
    String? amountTooManyDecimals,
    String? otpIncomplete,
    String? showPasswordTooltip,
    String? hidePasswordTooltip,
    String? capsLockActive,
    String? passwordTooShort,
    String? otpInvalid,
    MREValidationStrings? validation,
  }) {
    return MREFieldsStrings(
      clearTooltip: clearTooltip ?? this.clearTooltip,
      countryPickerTitle: countryPickerTitle ?? this.countryPickerTitle,
      countrySearchHint: countrySearchHint ?? this.countrySearchHint,
      noCountriesFound: noCountriesFound ?? this.noCountriesFound,
      removeImageTooltip: removeImageTooltip ?? this.removeImageTooltip,
      replaceImageTooltip: replaceImageTooltip ?? this.replaceImageTooltip,
      closeViewerTooltip: closeViewerTooltip ?? this.closeViewerTooltip,
      pasteImageLabel: pasteImageLabel ?? this.pasteImageLabel,
      attachedImageLabel: attachedImageLabel ?? this.attachedImageLabel,
      phoneTooShort: phoneTooShort ?? this.phoneTooShort,
      phoneTooLong: phoneTooLong ?? this.phoneTooLong,
      phoneInvalid: phoneInvalid ?? this.phoneInvalid,
      phoneUnknownCountry: phoneUnknownCountry ?? this.phoneUnknownCountry,
      phoneCountryNotAllowed:
          phoneCountryNotAllowed ?? this.phoneCountryNotAllowed,
      phoneMissingCountry: phoneMissingCountry ?? this.phoneMissingCountry,
      phoneTypeNotAllowed: phoneTypeNotAllowed ?? this.phoneTypeNotAllowed,
      amountInvalid: amountInvalid ?? this.amountInvalid,
      amountNegativeNotAllowed:
          amountNegativeNotAllowed ?? this.amountNegativeNotAllowed,
      amountZeroNotAllowed: amountZeroNotAllowed ?? this.amountZeroNotAllowed,
      amountBelowMinimum: amountBelowMinimum ?? this.amountBelowMinimum,
      amountAboveMaximum: amountAboveMaximum ?? this.amountAboveMaximum,
      amountTooManyDecimals:
          amountTooManyDecimals ?? this.amountTooManyDecimals,
      otpIncomplete: otpIncomplete ?? this.otpIncomplete,
      showPasswordTooltip: showPasswordTooltip ?? this.showPasswordTooltip,
      hidePasswordTooltip: hidePasswordTooltip ?? this.hidePasswordTooltip,
      capsLockActive: capsLockActive ?? this.capsLockActive,
      passwordTooShort: passwordTooShort ?? this.passwordTooShort,
      otpInvalid: otpInvalid ?? this.otpInvalid,
      validation: validation ?? this.validation,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MREFieldsStrings &&
        other.clearTooltip == clearTooltip &&
        other.countryPickerTitle == countryPickerTitle &&
        other.countrySearchHint == countrySearchHint &&
        other.noCountriesFound == noCountriesFound &&
        other.removeImageTooltip == removeImageTooltip &&
        other.replaceImageTooltip == replaceImageTooltip &&
        other.closeViewerTooltip == closeViewerTooltip &&
        other.pasteImageLabel == pasteImageLabel &&
        other.attachedImageLabel == attachedImageLabel &&
        other.phoneTooShort == phoneTooShort &&
        other.phoneTooLong == phoneTooLong &&
        other.phoneInvalid == phoneInvalid &&
        other.phoneUnknownCountry == phoneUnknownCountry &&
        other.phoneCountryNotAllowed == phoneCountryNotAllowed &&
        other.phoneMissingCountry == phoneMissingCountry &&
        other.phoneTypeNotAllowed == phoneTypeNotAllowed &&
        other.amountInvalid == amountInvalid &&
        other.amountNegativeNotAllowed == amountNegativeNotAllowed &&
        other.amountZeroNotAllowed == amountZeroNotAllowed &&
        other.amountBelowMinimum == amountBelowMinimum &&
        other.amountAboveMaximum == amountAboveMaximum &&
        other.amountTooManyDecimals == amountTooManyDecimals &&
        other.otpIncomplete == otpIncomplete &&
        other.showPasswordTooltip == showPasswordTooltip &&
        other.hidePasswordTooltip == hidePasswordTooltip &&
        other.capsLockActive == capsLockActive &&
        other.passwordTooShort == passwordTooShort &&
        other.otpInvalid == otpInvalid &&
        other.validation == validation;
  }

  @override
  int get hashCode => Object.hashAll([
    clearTooltip,
    countryPickerTitle,
    countrySearchHint,
    noCountriesFound,
    removeImageTooltip,
    replaceImageTooltip,
    closeViewerTooltip,
    pasteImageLabel,
    attachedImageLabel,
    phoneTooShort,
    phoneTooLong,
    phoneInvalid,
    phoneUnknownCountry,
    phoneCountryNotAllowed,
    phoneMissingCountry,
    phoneTypeNotAllowed,
    amountInvalid,
    amountNegativeNotAllowed,
    amountZeroNotAllowed,
    amountBelowMinimum,
    amountAboveMaximum,
    amountTooManyDecimals,
    otpIncomplete,
    showPasswordTooltip,
    hidePasswordTooltip,
    capsLockActive,
    passwordTooShort,
    otpInvalid,
    validation,
  ]);
}

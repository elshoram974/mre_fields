import 'package:flutter/foundation.dart';

/// Messages for the general-purpose validators (`MREValidators`) and the
/// password rules (`MREPasswordRules`). English by default.
///
/// Register translated texts through `MREFieldsStrings.validation`:
///
/// {@example /doc/snippets/validation.dart#translate}
///
/// Messages that mention a number use a placeholder: `{min}` in [tooShort] and
/// `{max}` in [tooLong] and [passwordTooLong].
///
/// {@category Validation}
@immutable
class MREValidationStrings {
  /// Creates a set of validation messages. Omitted values keep their English
  /// default.
  const MREValidationStrings({
    this.requiredField = 'This field is required',
    this.emailInvalid = 'Enter a valid email address',
    this.urlInvalid = 'Enter a valid web address',
    this.tooShort = 'Enter at least {min} characters',
    this.tooLong = 'Enter at most {max} characters',
    this.mismatch = 'The values do not match',
    this.passwordTooLong = 'Password must be at most {max} characters',
    this.passwordNeedsUppercase = 'Add an uppercase letter',
    this.passwordNeedsLowercase = 'Add a lowercase letter',
    this.passwordNeedsDigit = 'Add a digit',
    this.passwordNeedsSymbol = 'Add a symbol such as ! or #',
    this.passwordNoSpaces = 'Spaces are not allowed',
    this.passwordTooCommon = 'This password is too common',
    this.passwordContainsIdentity =
        'Do not use your name or email in the password',
    this.passwordMismatch = 'Passwords do not match',
  });

  /// Error when a required value is empty.
  final String requiredField;

  /// Error when an email address is malformed.
  final String emailInvalid;

  /// Error when a web address is malformed.
  final String urlInvalid;

  /// Error when a value is shorter than its minimum. Contains `{min}`.
  final String tooShort;

  /// Error when a value is longer than its maximum. Contains `{max}`.
  final String tooLong;

  /// Error when a value differs from the one it must match.
  final String mismatch;

  /// Error when a password is longer than its maximum. Contains `{max}`.
  final String passwordTooLong;

  /// Error when a password has no uppercase letter.
  final String passwordNeedsUppercase;

  /// Error when a password has no lowercase letter.
  final String passwordNeedsLowercase;

  /// Error when a password has no digit.
  final String passwordNeedsDigit;

  /// Error when a password has no symbol.
  final String passwordNeedsSymbol;

  /// Error when a password contains whitespace.
  final String passwordNoSpaces;

  /// Error when a password is on the list of common passwords.
  final String passwordTooCommon;

  /// Error when a password contains the user's name or email.
  final String passwordContainsIdentity;

  /// Error when a password confirmation differs from the password.
  final String passwordMismatch;

  /// [tooShort] with `{min}` replaced by [min].
  String tooShortFor(int min) => tooShort.replaceAll('{min}', '$min');

  /// [tooLong] with `{max}` replaced by [max].
  String tooLongFor(int max) => tooLong.replaceAll('{max}', '$max');

  /// [passwordTooLong] with `{max}` replaced by [max].
  String passwordTooLongFor(int max) =>
      passwordTooLong.replaceAll('{max}', '$max');

  /// Returns a copy with the given values replaced.
  MREValidationStrings copyWith({
    String? requiredField,
    String? emailInvalid,
    String? urlInvalid,
    String? tooShort,
    String? tooLong,
    String? mismatch,
    String? passwordTooLong,
    String? passwordNeedsUppercase,
    String? passwordNeedsLowercase,
    String? passwordNeedsDigit,
    String? passwordNeedsSymbol,
    String? passwordNoSpaces,
    String? passwordTooCommon,
    String? passwordContainsIdentity,
    String? passwordMismatch,
  }) {
    return MREValidationStrings(
      requiredField: requiredField ?? this.requiredField,
      emailInvalid: emailInvalid ?? this.emailInvalid,
      urlInvalid: urlInvalid ?? this.urlInvalid,
      tooShort: tooShort ?? this.tooShort,
      tooLong: tooLong ?? this.tooLong,
      mismatch: mismatch ?? this.mismatch,
      passwordTooLong: passwordTooLong ?? this.passwordTooLong,
      passwordNeedsUppercase:
          passwordNeedsUppercase ?? this.passwordNeedsUppercase,
      passwordNeedsLowercase:
          passwordNeedsLowercase ?? this.passwordNeedsLowercase,
      passwordNeedsDigit: passwordNeedsDigit ?? this.passwordNeedsDigit,
      passwordNeedsSymbol: passwordNeedsSymbol ?? this.passwordNeedsSymbol,
      passwordNoSpaces: passwordNoSpaces ?? this.passwordNoSpaces,
      passwordTooCommon: passwordTooCommon ?? this.passwordTooCommon,
      passwordContainsIdentity:
          passwordContainsIdentity ?? this.passwordContainsIdentity,
      passwordMismatch: passwordMismatch ?? this.passwordMismatch,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MREValidationStrings &&
        other.requiredField == requiredField &&
        other.emailInvalid == emailInvalid &&
        other.urlInvalid == urlInvalid &&
        other.tooShort == tooShort &&
        other.tooLong == tooLong &&
        other.mismatch == mismatch &&
        other.passwordTooLong == passwordTooLong &&
        other.passwordNeedsUppercase == passwordNeedsUppercase &&
        other.passwordNeedsLowercase == passwordNeedsLowercase &&
        other.passwordNeedsDigit == passwordNeedsDigit &&
        other.passwordNeedsSymbol == passwordNeedsSymbol &&
        other.passwordNoSpaces == passwordNoSpaces &&
        other.passwordTooCommon == passwordTooCommon &&
        other.passwordContainsIdentity == passwordContainsIdentity &&
        other.passwordMismatch == passwordMismatch;
  }

  @override
  int get hashCode => Object.hashAll([
    requiredField,
    emailInvalid,
    urlInvalid,
    tooShort,
    tooLong,
    mismatch,
    passwordTooLong,
    passwordNeedsUppercase,
    passwordNeedsLowercase,
    passwordNeedsDigit,
    passwordNeedsSymbol,
    passwordNoSpaces,
    passwordTooCommon,
    passwordContainsIdentity,
    passwordMismatch,
  ]);
}

import 'package:flutter/widgets.dart';

import '../../theme/mre_fields_strings.dart';
import '../model/mre_otp_digits.dart';

/// Why a verification code is not valid.
///
/// {@category OTP}
enum MREOtpError {
  /// Nothing was entered.
  empty,

  /// Fewer characters than `length` were entered.
  incomplete,

  /// Contains characters outside the configured [MREOtpMode].
  invalidCharacters,
}

/// Localized text lookup for [MREOtpError] on [MREFieldsStrings].
///
/// {@category OTP}
extension MREOtpErrorText on MREFieldsStrings {
  /// Returns the localized message for [error].
  String otpError(MREOtpError error) {
    return switch (error) {
      MREOtpError.empty => validation.requiredField,
      MREOtpError.incomplete => otpIncomplete,
      MREOtpError.invalidCharacters => otpInvalid,
    };
  }
}

/// Validators for OTP and PIN verification codes.
///
/// {@category OTP}
abstract final class MREOtpValidators {
  /// Inspects [input] and returns why it is invalid, or null when valid.
  static MREOtpError? check(
    String input, {
    int length = 6,
    MREOtpMode mode = MREOtpMode.digitsOnly,
  }) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return MREOtpError.empty;
    }
    final strippedSeparators = trimmed.replaceAll(RegExp(r'[\s\-]'), '');
    final normalized = mreNormalizeOtpInput(
      strippedSeparators,
      length: strippedSeparators.length,
      mode: mode,
    );
    if (normalized.length != strippedSeparators.length) {
      return MREOtpError.invalidCharacters;
    }
    if (normalized.length < length) {
      return MREOtpError.incomplete;
    }
    return null;
  }

  /// Validates [input] directly without a widget and returns a localized error
  /// message, or `null` when valid.
  static String? validate(
    String input, {
    int length = 6,
    MREOtpMode mode = MREOtpMode.digitsOnly,
    bool required = false,
    MREFieldsStrings strings = const MREFieldsStrings(),
    String Function(MREOtpError error)? errorText,
  }) {
    return valid(
      length: length,
      mode: mode,
      required: required,
      strings: strings,
      errorText: errorText,
    )(input);
  }

  /// Form validator for an OTP / PIN string of [length].
  static FormFieldValidator<String> valid({
    int length = 6,
    MREOtpMode mode = MREOtpMode.digitsOnly,
    bool required = false,
    MREFieldsStrings strings = const MREFieldsStrings(),
    String Function(MREOtpError error)? errorText,
  }) {
    return (value) {
      final error = check(value ?? '', length: length, mode: mode);
      if (error == null || (!required && error == MREOtpError.empty)) {
        return null;
      }
      return errorText?.call(error) ?? strings.otpError(error);
    };
  }
}

import 'package:flutter/widgets.dart';

import '../../theme/mre_fields_strings.dart';
import '../model/mre_amount_value.dart';

/// Localized text lookup for [MREAmountError] on [MREFieldsStrings].
///
/// {@category Amount}
extension MREAmountErrorText on MREFieldsStrings {
  /// Returns the localized message for [error].
  String amountError(MREAmountError error) {
    return switch (error) {
      MREAmountError.empty => validation.requiredField,
      MREAmountError.invalid => amountInvalid,
      MREAmountError.negativeNotAllowed => amountNegativeNotAllowed,
      MREAmountError.zeroNotAllowed => amountZeroNotAllowed,
      MREAmountError.belowMinimum => amountBelowMinimum,
      MREAmountError.aboveMaximum => amountAboveMaximum,
      MREAmountError.tooManyDecimals => amountTooManyDecimals,
    };
  }
}

/// Validators for numeric and monetary text inputs.
///
/// {@category Amount}
abstract final class MREAmountValidators {
  /// Validates [input] directly without a widget and returns a localized error
  /// message, or `null` when valid.
  static String? check(
    String input, {
    int decimalDigits = 2,
    bool required = false,
    bool allowNegative = false,
    bool allowZero = true,
    double? min,
    double? max,
    String groupSeparator = ',',
    String decimalSeparator = '.',
    MREFieldsStrings strings = const MREFieldsStrings(),
    String Function(MREAmountError error)? errorText,
  }) {
    return valid(
      decimalDigits: decimalDigits,
      required: required,
      allowNegative: allowNegative,
      allowZero: allowZero,
      min: min,
      max: max,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
      strings: strings,
      errorText: errorText,
    )(input);
  }

  /// Validates a formatted or raw amount string.
  static FormFieldValidator<String> valid({
    int decimalDigits = 2,
    bool required = false,
    bool allowNegative = false,
    bool allowZero = true,
    double? min,
    double? max,
    String groupSeparator = ',',
    String decimalSeparator = '.',
    MREFieldsStrings strings = const MREFieldsStrings(),
    String Function(MREAmountError error)? errorText,
  }) {
    return (value) {
      final parsed = MREAmountValue.parse(
        value ?? '',
        decimalDigits: decimalDigits,
        allowNegative: allowNegative,
        allowZero: allowZero,
        min: min,
        max: max,
        groupSeparator: groupSeparator,
        decimalSeparator: decimalSeparator,
      );
      final error = parsed.error;
      if (error == null || (!required && error == MREAmountError.empty)) {
        return null;
      }
      return errorText?.call(error) ?? strings.amountError(error);
    };
  }
}

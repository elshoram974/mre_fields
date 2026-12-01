import 'package:flutter/foundation.dart';

import 'mre_amount_formatter.dart';

/// Why a numeric or monetary amount is not valid.
///
/// {@category Amount}
enum MREAmountError {
  /// Nothing was entered.
  empty,

  /// Input does not form a valid number.
  invalid,

  /// Negative numbers are disallowed.
  negativeNotAllowed,

  /// Zero is disallowed.
  zeroNotAllowed,

  /// Number is smaller than `min`.
  belowMinimum,

  /// Number is larger than `max`.
  aboveMaximum,

  /// More fractional digits than `decimalDigits` allows.
  tooManyDecimals,
}

/// A parsed numeric or monetary amount with exact minor-unit conversion.
///
/// Parse typed or pasted text, including Arabic-Indic (`١٢٣٤٫٥٠`) and Persian
/// (`۱۲۳۴.۵۰`) digits and grouped thousands:
///
/// {@example /doc/snippets/amount.dart#parse}
///
/// {@category Amount}
@immutable
final class MREAmountValue {
  const MREAmountValue._({required this.rawText, this.value, this.error});

  /// Normalized ASCII representation without group separators (for example,
  /// `'1250.50'` or `'-40'`), or empty when nothing valid was entered.
  final String rawText;

  /// Parsed floating-point value, or null when empty or unparseable.
  final double? value;

  /// Why the amount is not valid, or null when valid.
  final MREAmountError? error;

  /// Whether the amount is valid.
  bool get isValid => error == null;

  /// Reads [input] as an amount.
  factory MREAmountValue.parse(
    String input, {
    int decimalDigits = 2,
    bool allowNegative = false,
    bool allowZero = true,
    double? min,
    double? max,
    String groupSeparator = ',',
    String decimalSeparator = '.',
  }) {
    assert(decimalDigits >= 0, 'decimalDigits cannot be negative.');
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const MREAmountValue._(rawText: '', error: MREAmountError.empty);
    }

    final normalized = mreNormalizeAmountStrict(
      trimmed,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
    );
    if (normalized == null ||
        normalized == '-' ||
        normalized == '.' ||
        normalized == '-.') {
      return MREAmountValue._(
        rawText: normalized ?? '',
        error: MREAmountError.invalid,
      );
    }

    final isNegative = normalized.startsWith('-');
    if (isNegative && !allowNegative) {
      final parsed = double.tryParse(normalized);
      return MREAmountValue._(
        rawText: normalized,
        value: parsed,
        error: MREAmountError.negativeNotAllowed,
      );
    }

    final dotIndex = normalized.indexOf('.');
    if (dotIndex != -1) {
      final fractionLength = normalized.length - dotIndex - 1;
      if (decimalDigits == 0 || fractionLength > decimalDigits) {
        return MREAmountValue._(
          rawText: normalized,
          value: double.tryParse(normalized),
          error: MREAmountError.tooManyDecimals,
        );
      }
    }

    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      return MREAmountValue._(
        rawText: normalized,
        error: MREAmountError.invalid,
      );
    }

    final canonical = parsed == 0 ? '0' : normalized;
    if (parsed == 0 && !allowZero) {
      return MREAmountValue._(
        rawText: canonical,
        value: 0,
        error: MREAmountError.zeroNotAllowed,
      );
    }
    if (min != null && parsed < min) {
      return MREAmountValue._(
        rawText: normalized,
        value: parsed,
        error: MREAmountError.belowMinimum,
      );
    }
    if (max != null && parsed > max) {
      return MREAmountValue._(
        rawText: normalized,
        value: parsed,
        error: MREAmountError.aboveMaximum,
      );
    }

    return MREAmountValue._(rawText: normalized, value: parsed);
  }

  /// Exact integer minor units (for example, piastres, cents or fils) computed
  /// from [rawText] without floating-point rounding drift.
  ///
  /// For `'12.34'` with `decimalDigits: 2`, returns `BigInt.from(1234)`.
  /// Returns null when [rawText] cannot be converted at [decimalDigits].
  BigInt? minorUnits({int decimalDigits = 2}) {
    assert(decimalDigits >= 0, 'decimalDigits cannot be negative.');
    if (rawText.isEmpty ||
        rawText == '-' ||
        rawText == '.' ||
        rawText == '-.') {
      return null;
    }
    final negative = rawText.startsWith('-');
    final unsigned = negative ? rawText.substring(1) : rawText;
    final parts = unsigned.split('.');
    if (parts.length > 2) {
      return null;
    }
    final wholeText = parts[0].isEmpty ? '0' : parts[0];
    final fracText = parts.length == 2 ? parts[1] : '';
    if (fracText.length > decimalDigits) {
      return null;
    }
    final whole = BigInt.tryParse(wholeText);
    final paddedFrac = fracText.padRight(decimalDigits, '0');
    final frac = paddedFrac.isEmpty ? BigInt.zero : BigInt.tryParse(paddedFrac);
    if (whole == null || frac == null) {
      return null;
    }
    final scale = BigInt.from(10).pow(decimalDigits);
    final total = whole * scale + frac;
    return negative && total != BigInt.zero ? -total : total;
  }

  /// Formats [rawText] with [groupSeparator] and [decimalSeparator].
  String format({
    String groupSeparator = ',',
    String decimalSeparator = '.',
    int? decimalDigits,
    bool padDecimals = false,
  }) {
    if (rawText.isEmpty) {
      return '';
    }
    var work = rawText;
    if (decimalDigits != null && padDecimals && value != null) {
      final negative = work.startsWith('-');
      final unsigned = negative ? work.substring(1) : work;
      final parts = unsigned.split('.');
      final whole = parts[0].isEmpty ? '0' : parts[0];
      final frac = (parts.length == 2 ? parts[1] : '');
      final trimmedFrac = frac.length > decimalDigits
          ? frac.substring(0, decimalDigits)
          : frac.padRight(decimalDigits, '0');
      work =
          '${negative ? '-' : ''}$whole${decimalDigits > 0 ? '.$trimmedFrac' : ''}';
    }
    return mreFormatNormalizedAmount(
      work,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MREAmountValue &&
        other.rawText == rawText &&
        other.value == value &&
        other.error == error;
  }

  @override
  int get hashCode => Object.hash(rawText, value, error);

  @override
  String toString() => 'MREAmountValue($rawText, value: $value, error: $error)';
}

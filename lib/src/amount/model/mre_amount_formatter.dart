import 'package:flutter/services.dart';

int? _asciiDigit(int unit) {
  if (unit >= 0x30 && unit <= 0x39) {
    return unit;
  }
  if (unit >= 0x0660 && unit <= 0x0669) {
    return 0x30 + unit - 0x0660;
  }
  if (unit >= 0x06F0 && unit <= 0x06F9) {
    return 0x30 + unit - 0x06F0;
  }
  if (unit >= 0xFF10 && unit <= 0xFF19) {
    return 0x30 + unit - 0xFF10;
  }
  return null;
}

bool _isMinus(int unit) => unit == 0x2D || unit == 0x2212;

bool _isDecimalPoint(
  String char, {
  required String groupSeparator,
  required String decimalSeparator,
}) {
  if (char == decimalSeparator || char == '٫') {
    return true;
  }
  if (char == '.' && groupSeparator != '.') {
    return true;
  }
  if (char == ',' && groupSeparator != ',') {
    return true;
  }
  return false;
}

bool _isIgnorableGroupChar(
  String char, {
  required String groupSeparator,
  required String decimalSeparator,
}) {
  if (char == decimalSeparator) {
    return false;
  }
  return char == groupSeparator ||
      char == '٬' ||
      char == ' ' ||
      char == '\u00A0' ||
      char == '\u202F' ||
      char == "'";
}

/// Strictly normalizes [input] for `MREAmountValue.parse`, returning null when
/// unexpected letters, symbols or multiple decimal points appear.
///
/// {@category Amount}
String? mreNormalizeAmountStrict(
  String input, {
  String groupSeparator = ',',
  String decimalSeparator = '.',
}) {
  final out = StringBuffer();
  var seenDecimal = false;

  for (var i = 0; i < input.length; i++) {
    final unit = input.codeUnitAt(i);
    final char = input[i];
    final digit = _asciiDigit(unit);
    if (digit != null) {
      out.writeCharCode(digit);
    } else if (_isMinus(unit) && out.isEmpty) {
      out.write('-');
    } else if (_isDecimalPoint(
      char,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
    )) {
      if (seenDecimal) {
        return null;
      }
      seenDecimal = true;
      if (out.isEmpty || out.toString() == '-') {
        out.write('0');
      }
      out.write('.');
    } else if (_isIgnorableGroupChar(
      char,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
    )) {
      continue;
    } else {
      return null;
    }
  }
  return out.toString();
}

/// Normalizes [input] while typing: strips invalid characters, converts
/// non-ASCII digits, caps fractional digits at [decimalDigits], and enforces
/// [allowNegative].
///
/// {@category Amount}
String mreNormalizeAmountInput(
  String input, {
  int decimalDigits = 2,
  bool allowNegative = false,
  String groupSeparator = ',',
  String decimalSeparator = '.',
}) {
  final out = StringBuffer();
  var seenDecimal = false;
  var fracCount = 0;
  var wholeDigits = 0;
  var leadingZeros = 0;

  for (var i = 0; i < input.length; i++) {
    final unit = input.codeUnitAt(i);
    final char = input[i];
    final digit = _asciiDigit(unit);
    if (digit != null) {
      if (seenDecimal) {
        if (fracCount < decimalDigits) {
          out.writeCharCode(digit);
          fracCount++;
        }
      } else {
        if (digit == 0x30 && wholeDigits == 0) {
          if (leadingZeros == 0) {
            out.write('0');
            leadingZeros = 1;
          }
        } else {
          if (leadingZeros == 1 && wholeDigits == 0) {
            final current = out.toString();
            out.clear();
            out.write(current.substring(0, current.length - 1));
            leadingZeros = 0;
          }
          out.writeCharCode(digit);
          wholeDigits++;
        }
      }
    } else if (_isMinus(unit) && allowNegative && out.isEmpty) {
      out.write('-');
    } else if (decimalDigits > 0 &&
        !seenDecimal &&
        _isDecimalPoint(
          char,
          groupSeparator: groupSeparator,
          decimalSeparator: decimalSeparator,
        )) {
      seenDecimal = true;
      if (wholeDigits == 0 && leadingZeros == 0) {
        out.write('0');
        leadingZeros = 1;
      }
      out.write('.');
    }
  }
  return out.toString();
}

/// Inserts [groupSeparator] every three integer digits in a normalized amount.
///
/// {@category Amount}
String mreFormatNormalizedAmount(
  String normalized, {
  String groupSeparator = ',',
  String decimalSeparator = '.',
}) {
  if (normalized.isEmpty) {
    return '';
  }
  final negative = normalized.startsWith('-');
  final unsigned = negative ? normalized.substring(1) : normalized;
  final dot = unsigned.indexOf('.');
  final whole = dot == -1 ? unsigned : unsigned.substring(0, dot);
  final hasDecimal = dot != -1;
  final fraction = hasDecimal ? unsigned.substring(dot + 1) : '';

  final groupedWhole = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0 && groupSeparator.isNotEmpty) {
      groupedWhole.write(groupSeparator);
    }
    groupedWhole.write(whole[i]);
  }

  final prefix = negative ? '-' : '';
  final suffix = hasDecimal ? '$decimalSeparator$fraction' : '';
  return '$prefix$groupedWhole$suffix';
}

/// Formats numeric and monetary input live with thousands grouping, decimal
/// precision, Arabic/Persian digit conversion, and stable cursor tracking.
///
/// {@example /doc/snippets/amount.dart#basic}
///
/// {@category Amount}
class MREAmountInputFormatter extends TextInputFormatter {
  /// Creates an amount input formatter.
  const MREAmountInputFormatter({
    this.decimalDigits = 2,
    this.allowNegative = false,
    this.groupThousands = true,
    this.groupSeparator = ',',
    this.decimalSeparator = '.',
  }) : assert(decimalDigits >= 0, 'decimalDigits cannot be negative.');

  /// Maximum digits after the decimal separator (`0` for whole integers).
  final int decimalDigits;

  /// Whether a leading minus sign is accepted.
  final bool allowNegative;

  /// Whether to insert [groupSeparator] every three integer digits.
  final bool groupThousands;

  /// Character placed between thousands groups.
  final String groupSeparator;

  /// Character displayed for the decimal separator.
  final String decimalSeparator;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var normalized = mreNormalizeAmountInput(
      newValue.text,
      decimalDigits: decimalDigits,
      allowNegative: allowNegative,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
    );
    final oldNormalized = mreNormalizeAmountInput(
      oldValue.text,
      decimalDigits: decimalDigits,
      allowNegative: allowNegative,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
    );

    final cursor = newValue.selection.extentOffset.clamp(
      0,
      newValue.text.length,
    );
    var tokensBefore = mreNormalizeAmountInput(
      newValue.text.substring(0, cursor),
      decimalDigits: decimalDigits,
      allowNegative: allowNegative,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
    ).length;

    // Backspacing over a thousands separator deletes the preceding digit.
    final deletedGroupSeparator =
        groupThousands &&
        groupSeparator.isNotEmpty &&
        normalized == oldNormalized &&
        normalized.isNotEmpty &&
        newValue.text.length == oldValue.text.length - groupSeparator.length &&
        oldValue.selection.isCollapsed &&
        newValue.selection.isCollapsed &&
        newValue.selection.extentOffset < oldValue.selection.extentOffset &&
        tokensBefore > 0;

    if (deletedGroupSeparator) {
      normalized = mreNormalizeAmountInput(
        normalized.substring(0, tokensBefore - 1) +
            normalized.substring(tokensBefore),
        decimalDigits: decimalDigits,
        allowNegative: allowNegative,
        groupSeparator: '.',
        decimalSeparator: '.',
      );
      tokensBefore = (tokensBefore - 1).clamp(0, normalized.length);
    }

    final formatted = mreFormatNormalizedAmount(
      normalized,
      groupSeparator: groupThousands ? groupSeparator : '',
      decimalSeparator: decimalSeparator,
    );
    final offset = _offsetForTokenCount(
      formatted,
      tokensBefore,
      groupSeparator: groupThousands ? groupSeparator : '',
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  static int _offsetForTokenCount(
    String formatted,
    int targetTokens, {
    required String groupSeparator,
  }) {
    if (targetTokens <= 0 || formatted.isEmpty) {
      return 0;
    }
    var seen = 0;
    var i = 0;
    while (i < formatted.length) {
      if (groupSeparator.isNotEmpty &&
          formatted.startsWith(groupSeparator, i)) {
        i += groupSeparator.length;
        continue;
      }
      seen++;
      i++;
      if (seen == targetTokens) {
        return i;
      }
    }
    return formatted.length;
  }
}

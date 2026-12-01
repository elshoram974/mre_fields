import 'package:flutter/services.dart';

/// Characters accepted by an `MREOtpField`.
///
/// {@category OTP}
enum MREOtpMode {
  /// ASCII digits `0–9` (Arabic-Indic, Persian and full-width digits are
  /// converted automatically).
  digitsOnly,

  /// ASCII digits `0–9` and Latin letters `A–Z`.
  alphanumeric,
}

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

bool _isAsciiLetter(int unit) =>
    (unit >= 0x41 && unit <= 0x5A) || (unit >= 0x61 && unit <= 0x7A);

/// Normalizes [input] into an OTP string of at most [length] characters.
///
/// Converts Arabic-Indic, Persian and full-width digits to ASCII, strips spaces
/// and separators, and uppercases letters when [uppercase] is true.
///
/// {@category OTP}
String mreNormalizeOtpInput(
  String input, {
  required int length,
  MREOtpMode mode = MREOtpMode.digitsOnly,
  bool uppercase = true,
}) {
  assert(length > 0, 'OTP length must be positive.');
  final out = StringBuffer();
  for (var i = 0; i < input.length && out.length < length; i++) {
    final unit = input.codeUnitAt(i);
    final digit = _asciiDigit(unit);
    if (digit != null) {
      out.writeCharCode(digit);
    } else if (mode == MREOtpMode.alphanumeric && _isAsciiLetter(unit)) {
      final ch = String.fromCharCode(unit);
      out.write(uppercase ? ch.toUpperCase() : ch);
    }
  }
  return out.toString();
}

/// Formatter keeping an OTP input within [length] and [mode].
///
/// {@category OTP}
class MREOtpInputFormatter extends TextInputFormatter {
  /// Creates an OTP input formatter.
  const MREOtpInputFormatter({
    required this.length,
    this.mode = MREOtpMode.digitsOnly,
    this.uppercase = true,
  }) : assert(length > 0, 'OTP length must be positive.');

  /// Maximum code length.
  final int length;

  /// Accepted character class.
  final MREOtpMode mode;

  /// Whether Latin letters in [MREOtpMode.alphanumeric] are uppercased.
  final bool uppercase;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = mreNormalizeOtpInput(
      newValue.text,
      length: length,
      mode: mode,
      uppercase: uppercase,
    );
    final clampedCursor = newValue.selection.extentOffset.clamp(
      0,
      newValue.text.length,
    );
    final before = mreNormalizeOtpInput(
      newValue.text.substring(0, clampedCursor),
      length: length,
      mode: mode,
      uppercase: uppercase,
    );
    return TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(
        offset: before.length.clamp(0, normalized.length),
      ),
    );
  }
}
